"""A step that checks the strict heap: the one that makes a read of freed memory crash.

On the usual heap such a read shows only as a wrong number, and only when other data took
the freed block. With TZ_CHECK_FREED set, every block gets pages of its own and a freed
block goes back to the system, so a read of it stops the program at once. The judge runs
every program of the walk this way. This step checks that the heap does stop a program
that reads freed memory: without that, the runs of the judge would prove less.
"""

import os
import shutil
import subprocess

from heap.checks import Check, kChecks, kModule
from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step

kTools = ("tz.exe", "LLVM-C.dll", "lld-link.exe")
kReplaced = "list.tz"
kTimeout = 60
kStopped = "access violation"


def linked(source: str, target: str) -> None:
    """Puts a file in a new place without a copy where the disk allows it."""
    try:
        os.link(source, target)
    except OSError:
        shutil.copy(source, target)


def home_made(compiler: str, folder: str) -> str:
    """Makes a copy of the compiler whose library has the checks in place of a module.
    Returns the path of the compiler in the copy."""
    tools = os.path.dirname(compiler)
    home = os.path.join(folder, "home")
    if os.path.isdir(home):
        shutil.rmtree(home)
    os.makedirs(home)
    for name in kTools:
        linked(os.path.join(tools, name), os.path.join(home, name))
    library = os.path.join(home, "lib")
    shutil.copytree(os.path.join(tools, "lib"), library)
    path = os.path.join(library, kReplaced)
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(kModule)
    return os.path.join(home, kTools[0])


def ran(target: str, folder: str, strict: bool) -> tuple[int, str, str]:
    """Runs a program. Returns its exit code, what it printed and what it said."""
    env = dict(os.environ)
    env.pop("TZ_CHECK_FREED", None)
    if strict:
        env["TZ_CHECK_FREED"] = "1"
    try:
        one = subprocess.run(
            [target], cwd=folder, capture_output=True, timeout=kTimeout, env=env
        )
    except subprocess.TimeoutExpired:
        return -1, "", "does not end"
    out = one.stdout.decode("utf8", "replace").strip()
    return one.returncode, out, one.stderr.decode("utf8", "replace").strip()


class HeapStep(Step):
    name = "heap"
    about = "a read of freed memory stops the program: the judge runs on such a heap"

    def run(self, run: Run) -> Outcome:
        folder = run.folder(self.name)
        compiler = home_made(run.compiler, folder)
        stopped = 0
        for check in kChecks:
            trouble = self.trouble(check, compiler, folder)
            if trouble is not None:
                return Outcome(Status.FAILED, f"{check.name}: {trouble}")
            if check.prints is None:
                stopped += 1
        good = len(kChecks) - stopped
        note = f"{stopped} wrong programs are stopped, {good} right one runs"
        return Outcome(Status.PASSED, note)

    def trouble(self, check: Check, compiler: str, folder: str) -> str | None:
        """Builds the program of a check and runs it. Returns what went wrong."""
        source = f"{check.name}.tz"
        target = os.path.join(folder, f"{check.name}.exe")
        with open(os.path.join(folder, source), "w", encoding="utf-8") as file:
            file.write(check.program())
        if os.path.exists(target):
            os.remove(target)
        command = [compiler, "build", "-o", target, source]
        built = subprocess.run(command, cwd=folder, capture_output=True)
        if not os.path.exists(target):
            rows = (built.stdout + built.stderr).decode("utf8", "replace").splitlines()
            return f"does not build: {rows[0][:160] if rows else ''}"
        code, out, said = ran(target, folder, True)
        if check.prints is None:
            if code != 0 and kStopped in said:
                return None
            return f"{check.what} is not stopped (exit {code}, prints {out})"
        if code != 0 or out != check.prints:
            return f"on the strict heap: exit {code}, prints {out}, {said[:120]}"
        code, out, said = ran(target, folder, False)
        if code != 0 or out != check.prints:
            return f"on the usual heap: exit {code}, prints {out}, {said[:120]}"
        return None
