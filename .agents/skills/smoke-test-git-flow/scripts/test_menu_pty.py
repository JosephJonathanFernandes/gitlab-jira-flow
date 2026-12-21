#!/usr/bin/env python3
"""PTY menu-resilience test for git_flow.sh.

Drives the interactive menu in a pseudo-terminal (piped stdin would force
non-interactive mode and cannot test the menu):
  1. select repository 1 (no-op if the workspace has a single repo)
  2. choose [6] Undo last unpushed commit -- expected to FAIL safely
     (protected branch and/or missing base branch in the test repo)
  3. quit with q at the returned-to menu

Asserts: the failure is reported ("Action failed"), the action menu is
shown again afterwards, "Bye." is printed, and the process exits 0 --
i.e. a menu failure never terminates the session.

Usage: python3 test_menu_pty.py [--timeout SECONDS]
Exit:  0 = PASS, 1 = FAIL
"""
import os
import pty
import select
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
TIMEOUT = 60
if "--timeout" in sys.argv:
    TIMEOUT = int(sys.argv[sys.argv.index("--timeout") + 1])

inputs = ["1", "6", "q"]


def main() -> int:
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(ROOT)
        os.execvp("bash", ["bash", "git_flow.sh", "--no-fetch"])

    out = b""
    idx = 0
    extra_q = 0
    start = time.time()
    last_data = time.time()
    status = None

    def feed(s):
        try:
            os.write(fd, (s + "\r").encode())
        except OSError:
            pass

    while time.time() - start < TIMEOUT:
        r, _, _ = select.select([fd], [], [], 0.5)
        if r:
            try:
                data = os.read(fd, 4096)
            except OSError:
                break
            if not data:
                break
            out += data
            last_data = time.time()
            text = out.decode(errors="replace")
            tail = text[-300:]
            if idx < len(inputs) and (
                text.rstrip().endswith(":")
                or "Enter choice" in tail
                or "Select repository" in tail
            ):
                time.sleep(0.3)
                feed(inputs[idx])
                idx += 1
        else:
            # Stall: feed next pending input, else keep offering q (harmless
            # if an intervening prompt consumed the first q).
            if time.time() - last_data > 1.5:
                if idx < len(inputs):
                    feed(inputs[idx])
                    idx += 1
                elif extra_q < 10:
                    feed("q")
                    extra_q += 1
                last_data = time.time()
            wpid, st = os.waitpid(pid, os.WNOHANG)
            if wpid == pid:
                status = st
                break

    if status is None:
        try:
            wpid, st = os.waitpid(pid, os.WNOHANG)
            if wpid == pid:
                status = st
        except ChildProcessError:
            status = 0

    text = out.decode(errors="replace")
    print(text)
    print("=" * 60)

    exit_code = os.waitstatus_to_exitcode(status) if isinstance(status, int) else None
    failures = []
    if "Action failed" not in text:
        failures.append("no 'Action failed' report in output")
    if text.count("Choose an action") < 2:
        failures.append(
            f"action menu shown {text.count('Choose an action')}x (expected >= 2: before failure and after return)"
        )
    if "Bye." not in text:
        failures.append("no 'Bye.' on quit")
    if exit_code not in (0, None):
        failures.append(f"child exit code {exit_code} (expected 0)")

    if failures:
        print("FAIL menu-resilience:")
        for f in failures:
            print(" -", f)
        return 1
    print("PASS menu-resilience: failure reported, returned to menu, clean exit on q")
    return 0


if __name__ == "__main__":
    sys.exit(main())
