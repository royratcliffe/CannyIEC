"""Run CannyIEC regression tests in the CODESYS ScriptEngine.

Launch with ``run.ps1`` rather than standalone Python: the ScriptEngine
supplies the project, task and online APIs. The launcher manages the
temporary directory and sets ``CODESYS_TEST_RESULT`` to the expected
success marker path. It checks for that marker as well as the exit code.
"""

import io
import os
import re
import sys
from glob import glob


HEADER = re.compile(
    r"(?m)^(FUNCTION_BLOCK|FUNCTION|METHOD|PROPERTY)[ \t]+"
    r"(?:(PUBLIC|PRIVATE|PROTECTED|INTERNAL)[ \t]+)?(\w+)\b"
)


def import_fixture(app, path):
    """Import a complete Structured Text function block and return its name."""
    with io.open(path, encoding="utf-8-sig") as source:
        text = source.read().strip()
    # Use the last END_VAR so all declaration sections stay together.
    # An implementation comment must not contain a line that is just END_VAR.
    declaration, separator, implementation = text.rpartition("\nEND_VAR\n")
    header = HEADER.search(declaration)
    if (not separator or not implementation.endswith("\nEND_FUNCTION_BLOCK")
            or not header or header.group(1) != "FUNCTION_BLOCK"):
        raise ValueError("Expected a complete test function block: " + path)
    name = header.group(3)
    fixture = app.create_function_block(name)
    fixture.textual_declaration.replace(declaration + "\nEND_VAR")
    # CODESYS stores the implementation without the closing END_FUNCTION_BLOCK.
    fixture.textual_implementation.replace(implementation.rsplit("\n", 1)[0].strip())
    return name


def import_library(app, path):
    """Load the library from its PLCopen export, including graphical blocks."""
    if not os.path.isfile(path):
        raise IOError("CODESYS PLCopen library export not found: " + path)
    print("Importing PLCopen library: " + path)
    app.import_xml(dataOrPath=path)


def configure_task(app, cases):
    """Generate the regression program and schedule it on a 10 ms cyclic task.

    Every fixture exposes ``finished : BOOL`` and ``failures : INT``.
    Call each unfinished instance once per scan, then skip it once it sets
    ``finished`` so its result stays available for the host to read.
    """
    suite = app.create_program("Regression")
    declarations = ["PROGRAM Regression", "VAR", "    finished : BOOL;"]
    body = ["IF NOT finished THEN"]
    completion = []
    for case in cases:
        instance = "run" + case
        done = instance + ".finished"
        declarations.append("    %s : %s;" % (instance, case))
        body.extend(("    IF NOT %s THEN" % done, "        %s();" % instance, "    END_IF;"))
        completion.append(done)
    declarations.append("END_VAR")
    body.extend(("    finished := %s;" % " AND ".join(completion), "END_IF;"))
    suite.textual_declaration.replace("\n".join(declarations))
    suite.textual_implementation.replace("\n".join(body))
    task = app.create_task_configuration().create_task("RegressionTask")
    task.kind_of_task = KindOfTask.Cyclic
    task.interval = "t#10ms"
    task.pous.add("Regression")


def run_cases(app, cases):
    """Run the simulated application and raise on timeout or failed checks.

    The caller must verify simulation mode before login. If the suite times
    out, report the unfinished fixtures rather than reading partial counts.
    """
    with online.create_online_application(app) as target:
        target.login(OnlineChangeOption.Never, False)
        try:
            target.start()
            # Host polling does not drive the PLC task. Allow up to 10 seconds
            # of polling delays, in addition to the time spent reading values.
            for _ in range(100):
                if target.read_value("Regression.finished").upper() == "TRUE":
                    break
                system.delay(100)
            else:
                pending = [case for case in cases
                           if target.read_value("Regression.run%s.finished" % case).upper() != "TRUE"]
                raise RuntimeError("CODESYS simulation did not finish: " + (", ".join(pending) or "Regression"))

            failed = []
            for case in cases:
                value = target.read_value("Regression.run%s.failures" % case)
                # Strip an IEC type prefix such as INT# before parsing the count.
                failures = int(value.rsplit("#", 1)[-1])
                print("%s: %d failed checks" % (case, failures))
                if failures:
                    failed.append(case)
            if failed:
                raise RuntimeError("Failed simulation cases: " + ", ".join(failed))
        finally:
            target.logout()


def main():
    """Discover fixtures and run them in a disposable simulation project."""
    native_root = os.path.dirname(os.path.abspath(sys.argv[0]))
    fixture_paths = sorted(glob(os.path.join(native_root, "test_*.st")))
    if not fixture_paths:
        raise RuntimeError("No CODESYS test fixtures found in " + native_root)

    root = os.path.abspath(os.path.join(native_root, "..", ".."))
    result_path = os.environ["CODESYS_TEST_RESULT"]
    project = projects.create(os.path.join(os.path.dirname(result_path), "Regression.project"))
    try:
        # Control Win V3 x64 device description shipped with SP22 Patch 6.
        project.add("TestDevice", 4096, "0000 0004", "3.5.22.60")
        device = project.find("TestDevice")[0]
        # Read back the mode before allowing any online login to the device.
        device.set_simulation_mode(True)
        if not device.get_simulation_mode():
            raise RuntimeError("Refusing to log in: CODESYS simulation mode is not active.")
        app = project.active_application
        import_library(app, os.path.join(root, "CannyIEC.xml"))
        # The interface registration fixture implements this test-only interface.
        app.create_interface("IRegressionProbe")
        cases = [import_fixture(app, path) for path in fixture_paths]
        configure_task(app, cases)
        run_cases(app, cases)
    finally:
        project.close()

    # Publish success only after all checks pass and the project closes.
    with io.open(result_path, "w", encoding="ascii") as result:
        result.write(u"OK")


main()
