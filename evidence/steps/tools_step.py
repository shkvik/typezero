"""The first step: the tools the other steps stand on are there."""

import os
import re
import shutil
import subprocess
from collections.abc import Sequence

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step

kNode = 24
kFlags = ["--ownership", "--quiet", "--states"]
kProbe = """function probe(): int {
  const made: int[] = [1, 2];

  return made.length;
}

console.log(probe());
"""


def said(command: Sequence[str], folder: str) -> list[str]:
    """Runs a command in a folder. Returns the lines it printed."""
    done = subprocess.run(command, cwd=folder, capture_output=True)
    return (done.stdout + done.stderr).decode("utf8", "replace").splitlines()


class ToolsStep(Step):
    name = "tools"
    about = "the compiler under check prints its states, and node can be the judge"

    def run(self, run: Run) -> Outcome:
        if not os.path.isfile(run.compiler):
            return Outcome(Status.FAILED, f"no compiler at {run.compiler}")
        folder = run.folder(self.name)
        path = os.path.join(folder, "probe.tz")
        with open(path, "w", encoding="utf-8", newline="") as probe:
            probe.write(kProbe)
        rows = said([run.compiler, "types", "probe.tz", *kFlags], folder)
        if not any("hint state" in row for row in rows):
            return Outcome(Status.FAILED, "the compiler prints no states (--states)")
        node = shutil.which("node")
        if node is None:
            return Outcome(Status.FAILED, "node is not on PATH")
        rows = said([node, "--version"], folder)
        version = rows[0] if rows else ""
        major = re.match("v([0-9]+)", version)
        if major is None or int(major.group(1)) < kNode:
            return Outcome(Status.FAILED, f"node {kNode} or newer is needed")
        return Outcome(Status.PASSED, f"the compiler prints states, node is {version}")
