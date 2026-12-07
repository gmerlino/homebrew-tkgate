# TkGate for Homebrew

```sh
brew install gmerlino/tkgate/tkgate
brew install --cask xquartz
```

Start XQuartz and run `tkgate` from a terminal with `DISPLAY` configured.
On macOS, if necessary, use `export DISPLAY="$(launchctl getenv DISPLAY)"`.
The formula builds TkGate 2.1 from the Debian repack of the upstream release.
It depends on `gmerlino/tcl-tk/tcl-tk-x11` (Tcl/Tk 9.1) and this tap's
`pango-xft` (Pango 1.59 with Xft enabled). Both are keg-only and coexist
with Homebrew core's Aqua Tcl/Tk and Pango. Core Cairo and Harfbuzz suffice.

## Compatibility patch

`patches/tkgate-2.1-macos-tcl9.patch` updates Tcl/Tk APIs, Tcl 9 namespace
and variable trace syntax, macOS iconv detection and C headers. It also fixes
an invalid bit-mask shift in Verga that corrupted large integer display.
The build uses C17 for the legacy C source. The original source release is
old; these fixes do not imply that TkGate is actively maintained upstream.

## Verification (2026-12-07, Apple Silicon)

- Source builds and `brew test` pass for TkGate, Tcl/Tk X11 and Pango/Xft.
- Linkage checks pass; TkGate links to the isolated X11 Tk and Pango/Xft.
- Xvfb integration: GUI initializes, opens the supplied adder circuit, saves
  and reloads a copy, and enters simulation (`simOn=1`) without Tcl errors.
- Installed Verga: 64 of 67 upstream output comparisons pass exactly.
  `channel1` has a spelling mismatch in the expected output; `probe1` differs
  in the order of simultaneous notifications. `gatelevel` exposes upstream's
  incomplete Verilog drive-strength support (`fixme: drive strength`).
  This remains a functional limitation.

Run the formula's XOR/large-integer simulator test with:

```sh
brew test gmerlino/tkgate/tkgate
```

For GUI verification open `$(brew --prefix tkgate)/share/tkgate/test/tkgate/adder.v`,
check the diagram, save a copy, reopen it and start simulation.

The isolated automated GUI test is `python3 tests/gui-smoke.py` (requires
`DISPLAY`). Visual verification in XQuartz confirms that circuit and menus display correctly
and the simulation button is accessible. The automated GUI/Verga test additionally
sets the adder inputs to 7 and 8, steps the simulation and checks the actual reply:
`main.w22 8'hf @ 71` (sum 15) and nonzero simulation time. This verifies computation,
not just entering simulation mode.
