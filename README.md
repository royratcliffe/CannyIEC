

<!-- README.md is generated from README.qmd; edit the source instead. -->

# Canny IEC61131

CODESYS project workspace.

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
  `FirstCycle` flags the first program cycle, and `FLIP_FLOP` toggles on a
  rising edge.
- **Control and timing:** `AutoStarter` retries timed start commands until
  running feedback arrives or the request is removed.
  `BangBangControllerWithValueHysteresis` switches between separate value
  thresholds; `BangBangControllerWithTimeHysteresis` applies minimum times
  between switches. `PT1` is a first-order filter. `CTUR_TRIG` and
  `CTDR_TRIG` count up or down and emit a one-cycle pulse at the preset.
- **Data handling:** `BINGED` and `FB_BINGED` delay accepting a changed byte by
  the configured latency. `ByteStash`, `WordStash`, and `LongStash` stage
  byte, word and double-word values and report committed changes. `ConsHeap`
  manages a fixed-size heap of cons cells and a free list. `ByteLoadBank` and
  `LongLoadBank` manage byte- and double-word-sized banks
  of loads and report energising and energised bank sets. Their
  methods include
  `LoadForBank` and `LoadExclusivelyForBank` to register loads,
  `Energise` and `DeEnergise` to commit or remove a bank's load,
  `BanksForLoad` to find matching banks, and `EnergisingBanks` and
  `EnergisedBanks` to collect banks in each state.
- **Statistics:** `StatisticalAccumulator_REAL` and
  `StatisticalAccumulator_LREAL` maintain running statistics without storing
  the samples.

#### ring_buf

`ring_buf` provides fixed-capacity storage through `put_claim`/`put_ack` and
`get_claim`/`get_ack` method pairs. Claim methods return a contiguous range and
its offset. An acknowledgement may be partial: it commits only `ack_size`
elements and releases the unacknowledged remainder so it can be claimed again.
An `ack_size` greater than the outstanding claim returns `FALSE` without
changing the claim.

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

`Energise` finds a registered bank and passes its load mask to `LongStash`.
`DeEnergise` replaces the masks with their inverse before stashing the
result. `Energising` exposes the pending value from `LongStash.Committing`,
whereas `Energised` exposes the last committed value from
`LongStash.Committed`.

The function block processes pending changes when `EN` is `TRUE`. `ENO` is
set when the commit reports at least one changed bit. Call
`EnergisingBanks` or `EnergisedBanks` to collect matching bank identifiers
into a caller-provided array. `BanksForLoad` scans every registered entry and
counts banks whose set masks are present and whose reset masks are absent in
the supplied load value.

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
- **Time:** `SysTimeRtcHighResGet` reads the high-resolution RTC and reports
  its status; `SysTimeRtcHighResSet` advances the stored time only when the
  supplied timestamp is later. Call it early in each PLC cycle to maintain a
  monotonic high-resolution timestamp.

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
`.object` TextDocument blobs. Extract project sources to `st/` with:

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

Every Structured Text source under `st/` carries the MIT SPDX identifier
`SPDX-License-Identifier: MIT`.

## Structured Text Tests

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

### Headless CODESYS smoke test

On GitHub, select **Actions → Test CODESYS headless → Run workflow**.
The job installs CODESYS V3.5 SP22 Patch 6 on a GitHub-hosted Windows runner
and checks that a script runs with `--noUI`. It does not compile CannyIEC
or connect to a PLC.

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
  first-parent history, named `v0.1.2` or `0.1.2`.
- Build is the number of first-parent commits since that tag: the tag itself
  produces `0.1.2.0`, and five subsequent commits produce `0.1.2.5`.
- Other tag formats and tags on merged side branches are ignored. To begin a
  new patch cycle, explicitly create a new release tag.
- Full history and tags are required in build checkouts; shallow history or a
  missing baseline causes an error. Branch names do not affect the version.
- Uncommitted changes do not affect the number. Use a clean checkout for
  releases and record the Git SHA alongside build artifacts for traceability.

The script does not create tags. For an initial `0.1.0` baseline at the current
commit, run `git tag v0.1.0` explicitly.

Run the versioning tests with `python -m unittest discover -s scripts -p "test_*.py"`.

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
