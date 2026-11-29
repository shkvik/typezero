"""Checks the walk itself: a compiler with one rule switched off must be caught.

For each mutant the sources of the compiler (and third_party/llvm, which its package.json
names) are copied into the output folder, one place is changed there (the working tree is not
touched), the copy is built with the compiler under build/bin, and the walk runs on the result. The walk must find at least one hole in every
mutant; if it finds none, the walk is blind to that kind of hole and its "0 holes" on the real
compiler means nothing.

python evidence/walk/mutants.py [--tz <tz.exe that builds the mutants>] [--out <folder>]
Ends with code 1 when a mutant is not caught or cannot be built.
"""

import argparse
import os
import shutil
import subprocess
import sys

kRoot = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
kOwnership = "semantic/ownership/ownership-check/partial/"
kMutants: list[dict[str, str]] = [
    {
        "name": "no-block-ends",
        "what": "a borrow may be read after the block of its target has ended (TZ4059 is off)",
        "file": kOwnership + "ownership-check.partial.variables.tz",
        "old": "    if (frame == undefined || this.isLeftByReturn(stmt)) {\n      return;\n    }\n\n    const start = stmt.loc;",
        "new": "    if (frame == undefined || this.isLeftByReturn(stmt) || stmt.loc >= 0) {\n      return;\n    }\n\n    const start = stmt.loc;",
    },
    {
        "name": "no-kept-temporaries",
        "what": "a temporary value that something borrows from is freed right after the call",
        "file": kOwnership + "ownership-check.partial.call-results.tz",
        "old": "    const kept = this.keptLoans(expr, receiver, uses);\n",
        "new": "    const kept: Loan[] = [];\n",
    },
]

parser = argparse.ArgumentParser(
    description="Checks that the walk catches compilers with a rule switched off."
)
parser.add_argument(
    "--tz",
    default=os.path.join(kRoot, "build", "bin", "tz.exe"),
    help="the compiler that builds the mutants",
)
parser.add_argument(
    "--out",
    default=os.path.join(kRoot, "build", "evidence", "mutants"),
    help="folder for the files",
)
options = parser.parse_args()
builder = os.path.abspath(options.tz)
tools = os.path.dirname(builder)
out = os.path.abspath(options.out)
walk = os.path.join(kRoot, "evidence", "walk", "walk.py")


def built(mutant: dict[str, str]) -> str | None:
    """Builds the mutant compiler. Returns the path of its tz.exe, or None."""
    home = os.path.join(out, mutant["name"])
    sources = os.path.join(home, "compiler")
    if os.path.isdir(home):
        shutil.rmtree(home)
    shutil.copytree(os.path.join(kRoot, "compiler"), sources)
    shutil.copytree(
        os.path.join(kRoot, "third_party", "llvm"),
        os.path.join(home, "third_party", "llvm"),
    )
    path = os.path.join(sources, mutant["file"])
    text = open(path, encoding="utf-8").read()
    if mutant["old"] not in text:
        print(f"{mutant['name']}: the place to change is not found in {mutant['file']}")
        return None
    open(path, "w", encoding="utf-8", newline="").write(
        text.replace(mutant["old"], mutant["new"], 1)
    )
    target = os.path.join(home, "tz.exe")
    done = subprocess.run(
        [builder, "build", "-o", target, "main.tz"], cwd=sources, capture_output=True
    )
    if not os.path.exists(target):
        note = (
            (done.stdout + done.stderr).decode("utf8", "replace").strip().splitlines()
        )
        print(f"{mutant['name']}: does not build: {note[0][:200] if note else ''}")
        return None
    for name in ("LLVM-C.dll", "lld-link.exe"):
        shutil.copy(os.path.join(tools, name), home)
    shutil.copytree(os.path.join(tools, "lib"), os.path.join(home, "lib"))
    return target


failed = 0
for mutant in kMutants:
    compiler = built(mutant)
    if compiler is None:
        failed += 1
        continue
    folder = os.path.join(out, mutant["name"], "walk")
    done = subprocess.run(
        [sys.executable, walk, "2", "1", "--tz", compiler, "--out", folder],
        capture_output=True,
    )
    report = os.path.join(folder, "report.txt")
    rows = (
        open(report, encoding="utf-8").read().split("\n")
        if os.path.exists(report)
        else []
    )
    holes = next((row for row in rows if "holes " in row and "positions" in row), "")
    count = int(holes.split("holes ")[1]) if holes else 0
    if count > 0 and done.returncode == 1:
        print(f"{mutant['name']}: caught, {count} holes ({mutant['what']})")
    else:
        failed += 1
        print(f"{mutant['name']}: NOT caught ({mutant['what']})")
print(f"mutants: {len(kMutants) - failed} caught of {len(kMutants)}")
sys.exit(1 if failed else 0)
