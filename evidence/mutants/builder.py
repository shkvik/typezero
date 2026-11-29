"""Builds a mutant compiler.

The sources of the compiler (and third_party/llvm, which its package.json names) are
copied into the output folder and one place is changed in the copy; the working tree is
not touched. The copy is built with the compiler under check, and the tools that compiler
needs at run time are put next to the result.
"""

import os
import shutil
import subprocess

from mutants.mutant import Mutant

kTools = ("LLVM-C.dll", "lld-link.exe")


class BuildFailed(Exception):
    """The mutant could not be made; the text says why."""


def built(mutant: Mutant, root: str, builder: str, out: str) -> str:
    """Builds the mutant under `out`. Returns the path of its tz.exe."""
    home = os.path.join(out, mutant.name)
    sources = os.path.join(home, "compiler")
    if os.path.isdir(home):
        shutil.rmtree(home)
    shutil.copytree(os.path.join(root, "compiler"), sources)
    shutil.copytree(
        os.path.join(root, "third_party", "llvm"),
        os.path.join(home, "third_party", "llvm"),
    )
    path = os.path.join(sources, mutant.file)
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()
    old = mutant.old
    new = mutant.new
    if "\r\n" in text:
        old = old.replace("\n", "\r\n")
        new = new.replace("\n", "\r\n")
    if old not in text:
        raise BuildFailed(f"the place to change is not found in {mutant.file}")
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(text.replace(old, new, 1))
    target = os.path.join(home, "tz.exe")
    command = [builder, "build", "-o", target, "main.tz"]
    done = subprocess.run(command, cwd=sources, capture_output=True)
    if not os.path.exists(target):
        output = (done.stdout + done.stderr).decode("utf8", "replace").strip()
        rows = output.splitlines()
        raise BuildFailed(f"does not build: {rows[0][:200] if rows else ''}")
    tools = os.path.dirname(builder)
    for name in kTools:
        shutil.copy(os.path.join(tools, name), home)
    shutil.copytree(os.path.join(tools, "lib"), os.path.join(home, "lib"))
    return target
