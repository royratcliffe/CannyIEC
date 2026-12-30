

<!-- README.md is generated from README.qmd; edit the source instead. -->

# Canny IEC 61131

[![CODESYS tests](https://github.com/royratcliffe/CannyIEC/actions/workflows/test-codesys.yml/badge.svg?branch=master)](https://github.com/royratcliffe/CannyIEC/actions/workflows/test-codesys.yml)
[![matiec tests](https://github.com/royratcliffe/CannyIEC/actions/workflows/test-matiec.yml/badge.svg?branch=master)](https://github.com/royratcliffe/CannyIEC/actions/workflows/test-matiec.yml)

A CODESYS library of IEC 61131-3 function blocks and functions for control,
timing, data handling and statistics.
The "Canny" part aims for practically shrewd and efficient handling of
common control and data tasks in IEC 61131-3: a library of practical PLC
building blocks.

## Function Blocks and Functions

Structured Text templates and library sources live under `st/`.

### Function Blocks (FBs)

Function blocks encapsulate behaviour and may retain state between calls.
Use `st/fb.st` as the template for a function block. Methods belonging to a
function block can follow `st/fbm.st`. The library's function-block sources
are in `st/cannyiec/function_blocks/`.

Available blocks include:

- **Input conditioning and state:** `AsymmetricDebounce` uses separate rise
  and fall delays; `SymmetricDebounce` uses one delay for both. `Button`
  adds debounced state and press/release pulses. `WAS` reports a Boolean
  change and its elapsed time; `DIF` detects a change from the previous scan.
  `FirstCycle` flags the first call to each instance, and `FLIP_FLOP` toggles
  on a rising edge.
- **Control and timing:** `AutoStarter` retries timed start commands until
  running feedback arrives or the request is removed.
  `BangBangControllerWithValueHysteresis` switches between separate value
  thresholds; `BangBangControllerWithTimeHysteresis` applies minimum times
  between switches. `PT1` is a first-order filter. `CTUR_TRIG` pulses when
  the count reaches the preset; `CTDR_TRIG` loads the preset and pulses
  when the count reaches zero. `HeartbeatMonitor` measures heartbeat
  arrival intervals, jitter and lateness against an expected period, and
  can flag missing heartbeats with a timeout.
- **Data handling:** `FB_BINGED` delays accepting a changed byte by the
  configured latency. `ByteStash`, `WordStash`, and `LongStash` stage
  byte, word and double-word values and report committed changes. `ConsHeap`
  manages a fixed-size heap of cons cells and a free list. `ByteLoadBank` and
  `LongLoadBank` manage byte- and double-word-sized banks
  of loads and report energising and energised bank sets. Their
  methods include
  `LoadForBank` and `LoadExclusivelyForBank` to register loads,
  `Energise` and `DeEnergise` to stage load and unload requests,
  `BanksForLoad` to find matching banks, and `EnergisingBanks` and
  `EnergisedBanks` to collect banks in each state.
- **Statistics:** `StatisticalAccumulator_REAL` and
  `StatisticalAccumulator_LREAL` maintain running statistics without storing
  the samples.

#### ring_buf

`ring_buf` manages positions in a fixed-capacity buffer; the caller provides
the storage. `put_claim` and `get_claim` return the length and offset of a
contiguous range for writing or reading. Use `put_ack` or `get_ack` to report
how many elements you used. A partial acknowledgement releases the rest of
the claim so it can be claimed again. An `ack_size` greater than the
outstanding claim returns `FALSE` without changing it.

#### AutoStarter

`AutoStarter` generates a timed start command while an engagement request is
active. Its `tEngaging` and `tStarting` inputs default to `T#3S`. After
`xEngage` becomes `TRUE`, the block waits for `tEngaging`, asserts `xStart` for
`tStarting`, then waits another `tEngaging` before trying again. The cycle
stops when `xRunning` becomes `TRUE` or `xEngage` becomes `FALSE`; `xStart` is
deasserted when the start phase ends.

The sequence is:

![AutoStarter state transitions](README_files/mediabag/autostarter-states.png)

Call the function block cyclically and use its output to drive the equipment's
start command:

``` iecst
fbAutoStarter(
    tEngaging := T#3S,
    tStarting := T#3S,
    xRunning := xMotorRunning,
    xEngage := xAutoStart
);
xMotorStart := fbAutoStarter.xStart;
```

The block has no failure or timeout output. If running feedback never arrives,
it continues retrying while `xEngage` remains `TRUE`. Timing is limited by the
PLC task cycle.

#### HeartbeatMonitor

Update the library clock with `SysTimeRtcHighResSet` before calling
`HeartbeatMonitor`. Use monotonically increasing timestamps in a consistent
unit, and supply `tExpectedPeriod` and `tTimeout` in that same unit. With the
timeout enabled, update the clock on every scan, even if no heartbeat arrives.
Call the block each scan with `xReceived := TRUE` only for a new heartbeat:

``` iecst
(* 100 ms period and 300 ms timeout with a microsecond RTC. *)
fbHeartbeat(xReceived := xNewHeartbeat, tExpectedPeriod := 100000,
            tTimeout := 300000);
```

The first arrival sets the baseline. For each subsequent arrival,
`xNewSample` is `TRUE` for one call. `tInterval` is the time since the
previous arrival, `tJitter` is the absolute difference from
`tExpectedPeriod`, and `tLateBy` is that difference only when the interval
is longer than expected (zero otherwise). All three outputs use the RTC
timestamp unit without conversion. With a 100,000 microsecond period, an
interval of 95,000 gives 5,000 microseconds of jitter and zero lateness;
an interval of 100,037 gives 37 microseconds for both.

The timing measurements retain the latest sample until `xReset` is set
or the period is zero (`xInvalidPeriod`). Both clear the measurements
and baseline.

Set `tTimeout` to a non-zero value to start monitoring on the first scan
with a valid clock, even if no heartbeat has arrived. `xTimedOut` becomes
`TRUE` when the elapsed time reaches `tTimeout`. A valid heartbeat clears
it and restarts the countdown, even if it arrives on the deadline scan.
Setting `xReset`, a zero period or `tTimeout := 0` (the default) clears
the timeout and disarms monitoring. A timeout does not clear the last
sample or its baseline; the next heartbeat still reports the full gap.

If the clock is unset or earlier than either timing baseline,
`xClockError` is `TRUE` for the current scan and the timeout and
measurement state are unchanged. A heartbeat timestamp equal to the
previous accepted one also raises `xClockError` and does not restart the
countdown. A stalled clock cannot advance the timeout.

Receive events alone cannot reveal true network latency. The measurements
include timing variation introduced by the receiver's scan cycle.

#### LongLoadBank

![LongLoadBank classes and relationships](README_files/mediabag/longloadbank-classes.png)

`LongLoadBank` associates each `LOAD_BANK` identifier with a `LongSetReset`
value. The set and reset masks describe how that bank changes the 32-bit load
state. Registered banks and their load masks are held in `ConsHeap` entries;
`head` identifies the start of the linked list.

Use `LoadForBank` to register a bank and its set/reset masks. It returns
`TRUE` if a free cons cell is available. `LoadExclusivelyForBank` is a
convenience method: it sets both masks to the supplied bit mask, so the bank
requires only those bits and excludes conflicting states.

`Energise` stages a registered bank's masks in `LongStash`. `Reset_u32` is a
retain mask: a zero clears the corresponding bit before `Set_u32` is applied.
`DeEnergise` stages the complemented masks with their roles swapped.

When `EN` is `TRUE`, the block commits the bits selected by `Mask_u32`
(all bits by default). `ENO` is `TRUE` if at least one selected bit changes.
`Energised` is the committed load; `Energising` is the mask of bits where
the staged and committed loads differ.

`BanksForLoad` matches a bank if the supplied load contains every bit in
`Set_u32` and no bits outside `Reset_u32`. It writes as many bank identifiers
as fit in the caller's array and returns the total number of matches.
`EnergisingBanks` and `EnergisedBanks` apply that same match to the respective
property values.

#### ByteLoadBank

`ByteLoadBank` provides the same bank registration, staging, commit, and
matching operations as `LongLoadBank`, using `BYTE` values and `ByteSetReset`
masks instead of `DWORD` values and `LongSetReset` masks. Registrations use the
shared `ByteBankLoadHeap` and `ByteBankLoads` globals.

#### Statistical accumulators

`StatisticalAccumulator_REAL` and `StatisticalAccumulator_LREAL` accept `REAL`
and `LREAL` samples respectively. Call `Acc(x := sample)` once per sample and
`Clear()` to reset the accumulator. The `Count` property gives the number of
currently accumulated samples. `Average`, `Minimum`, `Maximum`, `Sum` and
`Sum2` provide the mean, extremes, sum and sum of squares. `Variance` is the
population variance; `StDev` and `StDevP` are the sample and population
standard deviations respectively.

The accumulators use Welford's online algorithm, requiring constant memory
without retaining the samples. `Sum` and `Sum2` are derived from the running
statistics and are approximate. Once `Count` reaches the maximum `UDINT`
value, further samples are ignored until the count is reduced or reset.

`Rev(x := sample)` removes a previously accumulated value; the caller must
ensure the value is still included in the accumulated samples. It does not
recompute the minimum or maximum, so those properties may be invalid after a
reversal. Clear and re-accumulate the remaining samples if accurate extremes
are needed.

`Average`, `Variance`, `StDevP`, `Minimum` and `Maximum` return a quiet NaN
when the accumulator is empty. `StDev` returns NaN with fewer than two samples.
For example, in a cyclic task, use a one-cycle flag to add each new sample:

``` iecst
VAR
    stats : StatisticalAccumulator_REAL;
    newSample : BOOL;
    sample : REAL;
    average : REAL;
    sampleStDev : REAL;
END_VAR

IF newSample THEN
    stats.Acc(x := sample);
END_IF;
IF stats.Count >= 2 THEN
    average := stats.Average;
    sampleStDev := stats.StDev;
END_IF;
```

### Functions (FUNs)

Functions return a value and are suited to calculations that do not need
function-block instance state. Use `st/fun.st` as the function template. The
library's function sources are in `st/cannyiec/functions/`.

Available functions include:

- **Byte conversion:** `AU8_TO_U16` combines selected bytes into a `UINT`;
  `U16_TO_AU8` splits a `UINT` into selected byte-array positions.
- **Correlation:** `CrossCorrelate` computes cross-correlation;
  `CrossCorrelateUnitEnergy` returns the unit-energy-normalised result.
- **Predicates:** `ISIGNBIT` and `RSIGNBIT` test whether an integer or real is
  negative. `REPSILONEQ` compares real values within an epsilon.
  `IsTrivalentHolding` and `IsTrivalentKnown` test trivalent states.
- **Time:** `SysTimeRtcHighResGet` returns the stored high-resolution timestamp
  and reports `ERROR.TIME_OUT` until that timestamp is initialised.
  `SysTimeRtcHighResSet` accepts a timestamp from the caller only if it is
  later than the stored value. Supply the platform's clock value early in
  each PLC cycle; neither function reads the hardware clock.

Library information functions provide generated version data:

- `GetLibVersion` returns the library major, minor, service-pack and patch
  components.
- `GetLibVersionNumber` returns the encoded library version number.
- `IsLibReleased` reports whether the library is marked as released.

Supporting Structured Text also defines `ByteSetReset`, `WordSetReset` and
`LongSetReset` structures, `ConsCell` and `SYSTIME` types, trivalent and error
enumerations, and the `LOAD_BANK` and `CONS_REG` aliases. Global constants
include the cons-cell limit and nil value.

## Structured Text Source Synchronisation

The Structured Text under `st/` is kept in sync with the matching CODESYS
`.object` TextDocument blobs. The source-update workflow is:

![Structured Text source synchronisation flow](README_files/mediabag/st-source-sync.png)

Extract project sources to `st/` with:

``` sh
python scripts/extract_st.py
```

Update the project objects from `st/` with:

``` sh
python scripts/update_st.py --dry-run
python scripts/update_st.py
```

The update script validates that every labelled source section matches a
TextDocument before writing a project object. Use `st/fb.st` for function-block
templates, `st/fbm.st` for function-block methods and `st/fun.st` for function
templates.

## Structured Text Tests

![matiec and CODESYS simulation test workflows](README_files/mediabag/test-workflows.png)

### matiec tests

The matiec workflow builds the pinned compiler and runs executable tests for
`DIF`, `FirstCycle`, `ISIGNBIT` and `LowPass_s32`. It assembles source fragments
from `st/` with the per-unit tests in `tests/matiec/` into one IEC program,
removing static-analysis attributes from the temporary copy, then compiles
and runs the generated C. This is a focused subset, not a test of the
entire CODESYS library; matiec does not support all CODESYS extensions.

With Docker running in Linux container mode, select **Test with matiec
(Docker)** in VS Code's **Tasks: Run Task** picker. The task builds the pinned
compiler in a disposable Ubuntu container and runs the tests against a
read-only mount of the workspace.

To run the tests on Linux with a matiec installation and a C compiler:

``` sh
bash tests/matiec/run.sh /path/to/matiec-installation
```

### CODESYS simulation tests

On Windows, install CODESYS V3.5 SP22 Patch 6 (64-bit) with the Scripting
package, the Standard and FloatingPointUtils libraries, and PowerShell 7.
Select **Test with CODESYS (simulation)** in VS Code's **Tasks: Run Task**
picker, or run this from the repository root:

``` powershell
pwsh -NoProfile -File tests\codesys\run.ps1
```

For a non-default installation, set `CODESYS_EXE` to the executable path.
If you are not using the default CODESYS instance, set `CODESYS_INSTANCE_PATH`
to the instance directory; the launcher otherwise uses `AdditionalFolders\Default`
under the CODESYS installation.

On GitHub, select **Actions → Test CODESYS headless → Run workflow**.
The workflow also runs on pushes and pull requests that change the
[PLCopen export](CannyIEC.xml), the CODESYS tests or the workflow itself.
It installs CODESYS V3.5 SP22 Patch 6 on a GitHub-hosted Windows runner.
Both local and CI runs use `--noUI` and the built-in simulator, not matiec or
a physical PLC.

The fixtures exercise byte conversion, predicates, interpolation, correlation,
statistics, filters, timers, state machines, ring buffers, stashes, load banks
and interface registration. The runner discovers all `test_*.st` files in
[tests/codesys](tests/codesys). It fails if there are no fixtures, any check
fails or the suite times out. These are behavioural tests, not a measurement
of statement or branch coverage.

Every fixture declares `failures : INT` and `finished : BOOL` in `VAR_OUTPUT`.
The [runner](tests/codesys/run.py) calls each unfinished fixture once per
10 ms scan. Set `finished := TRUE` when the checks are done, even if some
have failed.

The runner imports the entire library from `CannyIEC.xml`, including
`AutoStarter` (SFC) and `FB_BINGED` (FBD). Only the test fixtures are loaded from
Structured Text files. After updating the native CODESYS library, select the
updated library file in the **export_plcopen** VS Code task and write the new
export to `CannyIEC.xml`. Changes made only under `project/` or `st/` do not
reach the simulator until the XML is refreshed.

The rolling-statistics fixture covers trimming a non-extreme sample; trimming
the oldest sample when it is the minimum can currently produce incorrect
statistics. The `FB_BINGED` fixture allows one scan at the accepted value to
re-arm the timer before testing the next change.

## VS Code Utility Tasks

Select **run tests** to run the Python utility tests without CODESYS.
**Git: Configure performance settings** enables the filesystem monitor and
untracked cache for the current clone.

The optional UDS diagnostic tasks require `python -m pip install -r scripts\requirements.txt`
and an authorised CAN connection. To inspect CANopen SDO writes from a
CODESYS `.object` file without connecting to a device, run
`python scripts\dump_sdo_writes.py path\to\device.object`.

## README Generation

Edit [README.qmd](README.qmd) or [skin.iuml](skin.iuml), then use
[Quarto](https://quarto.org/) to regenerate the GitHub-flavoured Markdown and
PNG diagrams. [PlantUML](https://plantuml.com/), Java and Graphviz must also be
installed and available on `PATH`:

``` sh
quarto render README.qmd
```

Each `plantuml` code block needs a unique identifier and `alt` text. Include
`skin.iuml` in each diagram to apply the shared styling.

## Git Hooks

This repo ships a tracked pre-commit hook (`scripts/pre-commit`) that
pretty-prints staged `.object` files, which CODESYS stores as minified JSON.
Git does not run tracked hooks automatically, so enable it once per clone:

``` sh
git config core.hooksPath scripts
```

The hook requires a `python3`/`python`/`py` interpreter on `PATH`; if none is
found it skips prettification without failing the commit.

## Project Version

`python scripts/update_version.py` updates the Project Information version as
`Major.Minor.Patch.Build`. Use `--dry-run` to preview without writing.

- Major, minor and patch come from the nearest release tag on HEAD's
  first-parent history. The tag may have three or four numeric components
  and an optional `v` prefix, for example `v0.1.2` or `v0.1.2.4`.
- Build starts at the tag's fourth component, or zero if omitted, and
  increases with each first-parent commit after that tag. Five commits
  after `v0.1.2.4` produce `0.1.2.9`.
- Other tag formats and tags on merged side branches are ignored. To begin a
  new patch cycle, explicitly create a new release tag.
- Full history and tags are required in build checkouts; shallow history or a
  missing baseline causes an error. Branch names do not affect the version.
- Uncommitted changes do not affect the number. Use a clean checkout for
  releases and record the Git SHA alongside build artefacts for traceability.

The script does not create tags. For an initial `0.1.0` baseline at the current
commit, run `git tag v0.1.0` explicitly.

Run the versioning tests with
`python -m unittest discover -s scripts -p "test_update_version.py"`.

## GitHub Releases

Preview a release using the version already stored in Project Information:

``` sh
python scripts/create_release.py --dry-run
```

Publish it with:

``` sh
python scripts/create_release.py
```

The script requires Git and an authenticated GitHub CLI (`gh auth login`).
It creates `vMajor.Minor.Patch.Build` (for example, `v0.2.0.42`) in the `origin`
repository with generated release notes, targeting the checked-out HEAD commit.
Commit and push your changes before publishing: the checkout must be clean,
including untracked files, and the Project Information object must be tracked.
An existing remote tag must point to HEAD; an existing release is left unchanged
and reported as a `gh` error. Dry-run only previews the command without contacting
GitHub or requiring a clean checkout.

The script does not update the stored version, commit files, or push commits.

## Licence

This project is licensed under the MIT Licence. See [LICENSE](LICENSE) for
details.
