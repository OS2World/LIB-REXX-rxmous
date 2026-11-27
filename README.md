# LIB-rxmous

Rxmous is a small OS/2 REXX DLL that reports mouse click positions on text
screens. It was written because the existing `REXXmous.dll` did not behave as
expected; the mouse-event logic was moved to C and worked without further
changes.

This tree rebuilds the original package with **Open Watcom 2** for
**ArcaOS** and **OS/2 Warp 4.52**. The three REXX entry points, their return
values and the original Freeware notice are preserved.

**Current package version: 1.01**

---

## Contents

- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Repository layout](#repository-layout)
- [Build details](#build-details)
- [Verify the build](#verify-the-build)
- [Running the samples](#running-the-samples)
- [Public API](#public-api)
- [Version information](#version-information)
- [Release notes](#release-notes)
- [Compatibility notes](#compatibility-notes)
- [License and credits](#license-and-credits)

---

## Requirements

Tested on the ArcaOS VM with the toolchain below. The same Toolkit level
targets Warp 4.52.

| Component | Location used by the build |
|---|---|
| Open Watcom 2.0.1 | `C:\WATCOM` |
| OS/2 Toolkit 4.5 headers/libraries | `C:\OS2TK45` |
| OS/2 command processor | `C:\OS2\CMD.EXE` |
| Build tools | `wcc386`, `wmake`, `wlink` |

If Open Watcom or the Toolkit is installed elsewhere, set `WATCOM` and
`OS2TK` before running the scripts, or edit the defaults in
`compile_wat.cmd`.

---

## Quick start

From the project root:

```cmd
compile_wat.cmd
```

That performs a clean build and writes the full compiler/linker output to
`compile.log`.

Expected result:

```text
dll\rxmous.dll  -- rebuilt Rxmous REXX DLL
```

---

## Repository layout

| Path | Purpose |
|---|---|
| `RELEASE-NOTES.txt` | Release summary for package version 1.01 |
| `Makefile.wat` | Open Watcom 2 `wmake` build file; run from the project root |
| `compile_wat.cmd` | Clean full build; writes `compile.log` |
| `src\rxmous.c` | Original C source with minimal Open Watcom 2 compatibility fixes |
| `dll\rxmous.lnk` | Watcom linker directives for the rebuilt DLL |
| `dll\rxmous.dll` | Rebuilt 32-bit OS/2 REXX DLL |
| `doc\rxmous.rme` | Original package description and return-value documentation |
| `doc\rxmous.orig.lnk` | Original Open Watcom 1.9 linker file |
| `doc\rxmouscl.orig.cmd` | Original Open Watcom 1.9 compile script |
| `sample\Rxmoustd.cmd` | Original interactive sample with double-click reporting |
| `sample\Rxmoustt.cmd` | Original interactive sample without double-click reporting |
| `sample\RxmousSmoke.cmd` | Non-interactive smoke test used during verification |

Generated object/map/log files are ignored by Git. The rebuilt DLL is
tracked. The original committed `Rxmous.obj` and `Rxmous.map` were generated
Open Watcom 1.9 outputs and were removed from tracking.

---

## Build details

Manual equivalent of `compile_wat.cmd`:

```cmd
set WATCOM=C:\WATCOM
set OS2TK=C:\OS2TK45
set PATH=%WATCOM%\binp;%WATCOM%\bin;%WATCOM%\bat;%OS2TK%\bin;%PATH%
set INCLUDE=%OS2TK%\h;%WATCOM%\h;%WATCOM%\h\os2
set LIB=%WATCOM%\lib386;%WATCOM%\lib386\os2;%OS2TK%\lib
set DPATH=%OS2TK%\msg
wmake -f Makefile.wat clean
wmake -f Makefile.wat
```

The original project used `wcc386 -wx -bd -d3` and an implicit library set.
This rebuild uses:

1. `wcc386 -bt=os2 -mf -5` with the Toolkit 4.5 headers.
2. `wlink @dll\rxmous.lnk` with `clib3r.lib`, `os2386.lib` and `rexx.lib`.
3. Explicit ordinals `1`, `2` and `3`, matching the original DLL.

Three small source changes were needed for Toolkit 4.5 / Open Watcom 2:

- Define `INCL_RXFUNC` so `rexxsaa.h` exposes `RexxFunctionHandler` and the
  registration APIs (`os2tk45\h\rexxsaa.h:449`).
- Add `APIENTRY` to the three handler definitions so they match the
  `RexxFunctionHandler` typedef (`os2tk45\h\rexxsaa.h:454-458`).
- Cast the `PCSZ` function-name table entries to `PSZ` for the
  `RexxRegisterFunctionDll` / `RexxDeregisterFunction` prototypes
  (`os2tk45\h\rexxsaa.h:463-469`, `os2tk45\h\rexxsaa.h:491-497`).

No behaviour, return value or exported name was changed.

---

## Verify the build

Check the BLDLEVEL signature:

```cmd
C:\OS2\BLDLEVEL.EXE dll\rxmous.dll
```

Expected signature:

```text
@#OS2World:1.001#@Rxmous 1.01 (Open Watcom 2)
```

`BLDLEVEL.EXE` displays revision `1.01` and file version `1.1`.

Inspect exports and imports:

```cmd
python lx_export.py dll\rxmous.dll --exports --imports
```

The rebuilt DLL exports exactly these three entry points:

```text
1  MousInit
2  ClickPos
3  MousClos
```

It imports from `REXXAPI`, `MOUCALLS` and `DOSCALLS`, matching the original
DLL's dependency set.

---

## Running the samples

Put the DLL directory on `BEGINLIBPATH`, then run the smoke test:

```cmd
set BEGINLIBPATH=%CD%\dll;%BEGINLIBPATH%
call sample\RxmousSmoke.cmd
```

Expected output on an idle text session:

```text
Rxmous 1.01 smoke test
rxfuncadd MousInit rc=0
MousInit rc=0
ClickPos()=[0 0 0 0]
ClickPos('D')=[0 0 0 0]
MousClos rc=0
done
```

The original interactive samples, `Rxmoustd.cmd` and `Rxmoustt.cmd`, loop
until interrupted and print each detected click position.

---

## Public API

Register the initialization entry point, then call `MousInit()`:

```rexx
call RxFuncAdd 'MousInit', 'Rxmous', 'MousInit'
rc = MousInit()
```

`MousInit()` opens the mouse and registers `ClickPos` and `MousClos` in the
REXX function AFT.

| Export | Parameters | Result |
|---|---|---|
| `MousInit` | none | Numeric `MouOpen` return code as a string; `0` on success |
| `ClickPos` | optional `'D'` to enable double-click reporting | `row column button timestamp`, or `0 0 0 0` if no button was pressed |
| `MousClos` | none | Deregisters the functions, closes the mouse and returns `0` |

Button values are `1`, `2`, `3`, and `D` for a detected double-click of button
1. See `doc\rxmous.rme` for the original examples.

---

## Version information

- Package version: **1.01**
- DLL BLDLEVEL signature: `@#OS2World:1.001#@Rxmous 1.01 (Open Watcom 2)`
- Original release name: `2019-05-22` (GitHub tag `rxmous`)

---

## Release notes

`RELEASE-NOTES.txt` contains the 1.01 package summary, build instructions,
preserved exports, verification results and compatibility notes.

---

## Compatibility notes

- 32-bit OS/2 only. The rebuilt DLL keeps the original 16-bit alias object
  generated by the MOU thunks.
- The source is compiled against Toolkit 4.5 headers; the MOU and REXX ABI
  facts used here are verified in `os2tk45\h\bsesub.h` and
  `os2tk45\h\rexxsaa.h`.
- The original samples are interactive and were not run to completion. The
  smoke test exercised all three exports on the VM.
- No physical mouse click or double-click was injected during verification;
  both `ClickPos()` forms returned the documented idle value.
- This is a functional rebuild, not a byte-for-byte reproduction of the
  original Open Watcom 1.9 binary.
- No new `C:\POPUPLOG.OS2` faults were recorded while loading and exercising
  the DLL.

---

## License and credits

Freeware. The original notice is preserved in the source and in
`doc\rxmous.rme`.

Original author:

- Jan Lambert (2007)

Original project description:

- <https://github.com/OS2World/LIB-rxmous>
