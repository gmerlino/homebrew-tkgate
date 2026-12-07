#!/usr/bin/env python3
"""Exercise the installed GUI with isolated preferences; requires DISPLAY."""
import os
import pathlib
import re
import shutil
import subprocess
import tempfile

prefix = pathlib.Path(subprocess.check_output(["brew", "--prefix", "tkgate"], text=True).strip())
if not os.environ.get("DISPLAY"):
    raise SystemExit("Set DISPLAY to a running XQuartz or Xvfb server")
with tempfile.TemporaryDirectory(prefix="tkgate-gui-") as temporary:
    work = pathlib.Path(temporary)
    fixture = work / "share"
    shutil.copytree(prefix / "share/tkgate", fixture)
    home = work / "home"
    home.mkdir()
    script = fixture / "scripts/tkgate.tcl"
    original = script.read_text()
    hook = '''
if {[catch {startTkGate $argv} message options]} {
    puts stderr [dict get $options -errorinfo]; exit 1
}
after 2000 {
    if {[catch {
        gat_load [file join $env(TKGATE_HOME) test tkgate adder.v]
        gat_saveCircuit [file join $env(HOME) adder-saved.v]
        gat_load [file join $env(HOME) adder-saved.v]
        gat_setMajorMode simulate
        update
        if {!$simOn} {error "Simulator did not start"}
    } message options]} {
        puts stderr [dict get $options -errorinfo]; exit 1
    }
    after 1000 {
        rename gat_scopeCommand original_scopeCommand
        proc gat_scopeCommand {command} {
            puts "SIM_REPLY $command"
            original_scopeCommand $command
        }
        Simulator::cmdSend {$set main.w19 8'h7}
        Simulator::cmdSend {$set main.w0 8'h8}
        Simulator::stepEpoch 100
        after 1000 {
            Simulator::cmdSend {$show main.w22}
            Simulator::cmdSend {$time}
        }
    }
    after 4000 {
        if {!$simOn} {exit 1}
        puts "TKGATE_GUI_OK [tk windowingsystem] [info patchlevel] sim=$simOn"
        exit 0
    }
}
'''
    assert original.count("startTkGate $argv") == 1
    script.write_text(original.replace("startTkGate $argv", hook))
    env = {"HOME": str(home), "TKGATE_HOME": str(fixture),
           "DISPLAY": os.environ["DISPLAY"], "LANG": "en_US.UTF-8",
           "TMPDIR": str(work), "PATH": f"{prefix / 'bin'}:/opt/homebrew/bin:/usr/bin:/bin"}
    result = subprocess.run([str(prefix / "bin/tkgate"), "-n"], cwd=work,
                            env=env, capture_output=True, text=True, timeout=30)
    print(result.stdout, end="")
    print(result.stderr, end="")
    if result.returncode or "TKGATE_GUI_OK x11" not in result.stdout:
        raise SystemExit(result.returncode or 1)
    assert (home / "adder-saved.v").stat().st_size > 0
    assert re.search(r"tell \$show main\.w22 8'hf @ [1-9][0-9]*", result.stdout), "7+8 did not produce 15"
    assert re.search(r"SIM_REPLY time @ [1-9][0-9]*", result.stdout), "Simulation time did not advance"
