"""Checks the proofs of the model: python evidence/model/build.py

Lean reads every file of the model. A file with an unproved claim does not pass, and at the
end Lean itself prints what the main claims rest on.
"""

import os
import subprocess
import sys
from pathlib import Path

kHere = Path(__file__).resolve().parent
kTools = kHere.parent.parent / "build" / "lean"
kBin = kTools / "toolchain" / "lean-4.37.0-windows" / "bin"
kLean = kBin / "lean.exe"
kLibrary = kTools / "out" / "lib" / "lean"


def environment() -> dict[str, str]:
    """Where Lean finds its own programs and the files of the model that are built."""
    path = str(kBin) + os.pathsep + os.environ.get("PATH", "")
    return {**os.environ, "PATH": path, "LEAN_PATH": str(kLibrary)}


def main() -> int:
    if not kLean.exists():
        print(f"Lean is not here: {kLean}")
        return 1
    done = subprocess.run([str(kBin / "lake.exe"), "build"], cwd=kHere, env=environment(),
                          capture_output=True, text=True, encoding="utf-8")
    text = (done.stdout + done.stderr).strip()
    print(text)
    return 0 if done.returncode == 0 and "sorry" not in text else 1


if __name__ == "__main__":
    sys.exit(main())
