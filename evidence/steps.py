"""The steps of the evidence pipeline. main.py puts them in order.

Made: ToolsStep, WalkStep (for the groups of moves that are ready), MutantsStep, RulesStep.
Only designed: KindsStep, StateStep, HeapStep, ModelStep. Their `run` shows how the check
goes, and the methods it calls are stubs that say what is missing.
"""

import os
import re
import shutil
import subprocess
import sys
from collections.abc import Sequence

from alphabet import Group, Move, kGroups, kRules
from pipeline import Outcome, Run, Status, Step

kHere = os.path.dirname(os.path.abspath(__file__))
kWalk = os.path.join(kHere, "walk", "walk.py")
kMutants = os.path.join(kHere, "walk", "mutants.py")
kNode = 24
kProbe = """function probe(): int {
  const made: int[] = [1, 2];

  return made.length;
}

console.log(probe());
"""


def said(command: Sequence[str], folder: str) -> tuple[int, list[str]]:
    """Runs a command in a folder. Returns its exit code and the lines it printed."""
    done = subprocess.run(command, cwd=folder, capture_output=True)
    text = (done.stdout + done.stderr).decode("utf8", "replace")
    return done.returncode, text.splitlines()


def number_after(word: str, text: str) -> int:
    """The number that stands after a word in a report, or -1."""
    found = re.search(word + " ([0-9]+)", text)
    return int(found.group(1)) if found else -1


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
        flags = ["--ownership", "--quiet", "--states"]
        _, rows = said([run.compiler, "types", "probe.tz", *flags], folder)
        if not any("hint state" in row for row in rows):
            return Outcome(Status.FAILED, "the compiler prints no states (--states)")
        node = shutil.which("node")
        if node is None:
            return Outcome(Status.FAILED, "node is not on PATH")
        _, rows = said([node, "--version"], folder)
        version = rows[0] if rows else ""
        major = re.match("v([0-9]+)", version)
        if major is None or int(major.group(1)) < kNode:
            return Outcome(Status.FAILED, f"node {kNode} or newer is needed")
        return Outcome(Status.PASSED, f"the compiler prints states, node is {version}")


class WalkStep(Step):
    """Walks the states of the ownership check with the moves of some groups: the last
    group is the new one, the groups before it were walked by the steps before."""

    def __init__(self, groups: Sequence[Group], variables: int, depth: int) -> None:
        self.groups = list(groups)
        self.variables = variables
        self.depth = depth
        self.name = f"walk-{self.groups[-1].name}"
        self.about = f"no hole in: {self.groups[-1].about}"

    def run(self, run: Run) -> Outcome:
        self.refuse_unready()
        folder = run.folder(self.name)
        moves = ",".join(move.name for move in self.moves())
        bounds = [str(self.variables), str(self.depth)]
        places = ["--tz", run.compiler, "--out", folder, "--moves", moves]
        code, _ = said([sys.executable, kWalk, *bounds, *places], run.root)
        return self.outcome_of(code, os.path.join(folder, "report.txt"))

    def moves(self) -> list[Move]:
        return [move for group in self.groups for move in group.moves]

    def refuse_unready(self) -> None:
        """Stops the step while the walk cannot make some of its moves."""
        last = self.groups[-1]
        missing = [move.name for move in last.moves if not move.ready]
        first = [
            group.name
            for group in self.groups[:-1]
            if any(not move.ready for move in group.moves)
        ]
        if missing:
            raise NotImplementedError("moves not made yet: " + ", ".join(missing))
        if first:
            raise NotImplementedError("groups not made yet: " + ", ".join(first))

    def outcome_of(self, code: int, report: str) -> Outcome:
        if not os.path.exists(report):
            return Outcome(Status.FAILED, f"the walk wrote no report (code {code})")
        with open(report, encoding="utf-8") as file:
            text = file.read()
        facts = {
            "positions": number_after("positions", text),
            "pairs": number_after("pairs", text),
            "run": number_after("accepted", text),
            "holes": number_after("holes", text),
            "queue": number_after("left in the queue", text),
        }
        refused = text.split("rejected, by code")[-1].split("holes")[0]
        rules = set(re.findall("TZ[0-9]{4}", refused))
        note = (
            f"{facts['positions']} positions, {facts['pairs']} pairs, "
            f"{facts['run']} programs run, {facts['holes']} holes"
        )
        if facts["queue"] != 0:
            note += f", {facts['queue']} positions left unwalked"
        whole = code == 0 and facts["holes"] == 0 and facts["queue"] == 0
        status = Status.PASSED if whole else Status.FAILED
        return Outcome(status, note, facts, rules)


class MutantsStep(Step):
    name = "mutants"
    about = "the walk is not blind: it finds holes in compilers with a rule switched off"

    def run(self, run: Run) -> Outcome:
        folder = run.folder(self.name)
        places = ["--tz", run.compiler, "--out", folder]
        code, rows = said([sys.executable, kMutants, *places], run.root)
        last = rows[-1] if rows else "the check of the mutants printed nothing"
        missed = [row for row in rows if "NOT caught" in row or "does not build" in row]
        note = last.replace("mutants: ", "")
        if missed:
            note += "; " + missed[0]
        return Outcome(Status.PASSED if code == 0 else Status.FAILED, note)


class RulesStep(Step):
    """The count of rules the walk reaches may only grow: `at_least` is raised each time
    a new group of moves is made. The goal is every rule in kRules."""

    name = "rules"
    about = "the walk reaches no fewer rules of the ownership check than before"

    def __init__(self, at_least: int) -> None:
        self.at_least = at_least

    def run(self, run: Run) -> Outcome:
        aimed = {rule for group in kGroups for move in group.moves for rule in move.rules}
        orphans = sorted(set(kRules) - aimed)
        if orphans:
            return Outcome(Status.FAILED, "no move aims at: " + ", ".join(orphans))
        walked = [outcome for outcome in run.done if outcome.step.startswith("walk-")]
        if all(outcome.status is Status.TODO for outcome in walked):
            return Outcome(Status.SKIPPED, "no walk step ran before it")
        reached: set[str] = set()
        for outcome in walked:
            reached |= outcome.rules & set(kRules)
        note = f"{len(reached)} of {len(kRules)} rules reached"
        if len(reached) < self.at_least:
            return Outcome(Status.FAILED, f"{note}, it was {self.at_least}")
        return Outcome(Status.PASSED, note, {"reached": len(reached)}, reached)


class KindsStep(Step):
    name = "kinds"
    about = "the walk touches every kind of statement and expression the check knows"

    def run(self, run: Run) -> Outcome:
        known = self.known_kinds(run)
        walked = self.walked_kinds(run)
        note = f"{len(walked & known)} of {len(known)} kinds walked"
        missed = sorted(known - walked)
        if missed:
            return Outcome(Status.FAILED, f"{note}; not walked: {', '.join(missed)}")
        return Outcome(Status.PASSED, note)

    def known_kinds(self, run: Run) -> set[str]:
        """The names in StmtKind and ExprKind, read from the sources of the compiler."""
        raise NotImplementedError("the kinds are not read from the compiler yet")

    def walked_kinds(self, run: Run) -> set[str]:
        """The kinds the ownership check met in the programs of the walk steps."""
        raise NotImplementedError("the compiler cannot say which kinds it walked")


class StateStep(Step):
    """If two ways to one position get different answers to one next statement, the
    printed state misses a fact, and the walk has cut off positions it had to walk."""

    name = "state"
    about = "the printed state holds everything the answer of the compiler depends on"

    def run(self, run: Run) -> Outcome:
        twins = self.twins(run)
        split = 0
        for first, second in twins:
            for statement in self.next_statements(first):
                one = self.answer(run, first, statement)
                other = self.answer(run, second, statement)
                if one != other:
                    split += 1
        note = f"{len(twins)} pairs of ways to one position, {split} answered apart"
        return Outcome(Status.PASSED if split == 0 else Status.FAILED, note)

    def twins(self, run: Run) -> list[tuple[str, str]]:
        """Pairs of programs the walk reached by different ways and took for one position."""
        raise NotImplementedError("the walk does not keep the second way to a position")

    def next_statements(self, program: str) -> list[str]:
        """Every statement the alphabet allows after the program."""
        raise NotImplementedError("the moves cannot be asked for outside the walk")

    def answer(self, run: Run, program: str, statement: str) -> str:
        """What the compiler says to the program with the statement added: its state after
        it, or the code of the error."""
        raise NotImplementedError("one program cannot be checked outside the walk")


class HeapStep(Step):
    """Now a read of freed memory shows only as a wrong number, and only when other data
    took the freed block. On a heap that takes a freed block away it would crash."""

    name = "heap"
    about = "no accepted program reads memory that was freed"

    def run(self, run: Run) -> Outcome:
        programs = self.accepted_programs(run)
        crashed = [program for program in programs if self.crashes(run, program)]
        note = f"{len(programs)} programs on the strict heap, {len(crashed)} crashed"
        return Outcome(Status.PASSED if not crashed else Status.FAILED, note)

    def accepted_programs(self, run: Run) -> list[str]:
        """The programs the walk steps built and ran."""
        raise NotImplementedError("the walk does not keep the programs it ran")

    def crashes(self, run: Run, program: str) -> bool:
        """Builds the program for the strict heap and runs it."""
        raise NotImplementedError("the runtime has no heap that takes a freed block away")


class ModelStep(Step):
    """node only judges the programs the compiler accepted. A model of the core of the
    language (planned in Lean) answers for every program, so refusals are checked too."""

    name = "model"
    about = "the compiler accepts nothing the model of the language refuses"

    def run(self, run: Run) -> Outcome:
        programs = self.walked_programs(run)
        holes = 0
        strict = 0
        for program in programs:
            compiler = self.compiler_accepts(run, program)
            model = self.model_accepts(run, program)
            if compiler and not model:
                holes += 1
            if model and not compiler:
                strict += 1
        note = (
            f"{len(programs)} programs, {holes} accepted against the model, "
            f"{strict} refused though the model accepts"
        )
        return Outcome(Status.PASSED if holes == 0 else Status.FAILED, note)

    def walked_programs(self, run: Run) -> list[str]:
        """Every program of the walk steps, the refused ones too."""
        raise NotImplementedError("the walk does not keep the programs it checked")

    def compiler_accepts(self, run: Run, program: str) -> bool:
        raise NotImplementedError("one program cannot be checked outside the walk")

    def model_accepts(self, run: Run, program: str) -> bool:
        """Asks the model whether the program can ever touch freed memory."""
        raise NotImplementedError("there is no model of the language yet")
