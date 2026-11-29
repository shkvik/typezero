"""Breadth-first walk over the states of the ownership check.

A position is what `tz types --ownership --states` prints after the last statement of a small
function, plus what the walk itself knows (which variables are in scope, how deep the blocks
are, whether the target of a borrow was written since the borrow was taken). A move is one
statement of a small alphabet. Every new pair (position, move) is written as a function, checked
by the compiler and, when the compiler accepts it, built with --check-counts, run with the leak
report and compared with what node prints for the same text. A pair that was seen is not
walked again: it is the same position reached another way.

A hole is a program the compiler accepts that crashes, panics, leaks or prints another number
than node. The walk ends with code 1 when it finds one.

python evidence/walk/walk.py [variables=2] [depth=1] [levels=40] [--tz <tz.exe>] [--out <folder>]
Needs node 24 or newer on PATH (it runs the same text with the types stripped).
Writes <out>/report.txt and one file for each hole; <out> is build/evidence/walk by default.
"""
import argparse
import os
import re
import subprocess
import sys
import time

kRoot = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
parser = argparse.ArgumentParser(description="Walks the states of the ownership check breadth-first.")
parser.add_argument("variables", nargs="?", type=int, default=2, help="how many variables a program may have")
parser.add_argument("depth", nargs="?", type=int, default=1, help="how deep the blocks may be")
parser.add_argument("levels", nargs="?", type=int, default=40, help="stop after this many moves")
parser.add_argument("--tz", default=os.path.join(kRoot, "build", "bin", "tz.exe"), help="the compiler to check")
parser.add_argument("--out", default=os.path.join(kRoot, "build", "evidence", "walk"), help="folder for the files")
options = parser.parse_args()
max_vars = options.variables
max_depth = options.depth
max_levels = options.levels
exe = os.path.abspath(options.tz)
kOut = os.path.abspath(options.out)
os.makedirs(kOut, exist_ok=True)
kBatch = 300

kHead = """class Doc {
  public readonly name: string;
  public visits: int;

  public constructor(name: string) {
    this.name = name;
    this.visits = 0;
  }
}

function made(): Doc[] {
  const items: Doc[] = [];

  items.push(new Doc("first"));
  items.push(new Doc("second one"));
  items.push(new Doc("3"));

  return items;
}

function same(items: Lent<Doc[]>): Read<Doc[]> {
  return items;
}

function count(items: Read<Doc[]>): int {
  let total = 0;

  for (const item of items) {
    total += item.name.length;
  }

  return total;
}

function consume(items: Own<Doc[]>): int {
  return items.length;
}

function noise(): Doc[] {
  const items: Doc[] = [];

  for (let index = 0; index < 8; index += 1) {
    items.push(new Doc(`noise that is long ${index}`));
  }

  return items;
}

"""
kNoise = "  total += noise().length - 8;"


def root_of(loan):
    return re.match(r"^[a-z]+[0-9]*", loan).group(0)


class Node:
    """A program (a list of moves) with what is known about the position after it."""

    def __init__(self, moves, kinds, scopes, depth, dirty, state):
        self.moves = moves
        self.kinds = kinds      # of each variable: "own" or "ref"
        self.scopes = scopes    # of each variable: the block depth it lives at, or -1 when its block ended
        self.depth = depth
        self.dirty = dirty      # of each variable: tags of what happened to the target of its borrow
        self.state = state      # {name: (flags, [loans])} as the compiler printed it

    def key(self):
        alive = [index for index, scope in enumerate(self.scopes) if scope >= 0]
        needed = set(f"v{index}" for index in alive)
        for index in alive:
            for loan in self.state.get(f"v{index}", ("", []))[1]:
                needed.add(root_of(loan))
        shown = []
        for name in sorted(needed):
            flags, loans = self.state.get(name, ("?", []))
            shown.append(f"{name}:{flags}{''.join('>' + loan for loan in sorted(loans))}")
        context = tuple((self.kinds[index], self.scopes[index], "".join(sorted(self.dirty[index])))
                        for index in range(len(self.kinds)))
        return (" ".join(shown), context, self.depth)


def moves_from(node):
    count = len(node.kinds)
    alive = [index for index, scope in enumerate(node.scopes) if scope >= 0]
    found = []
    if count < max_vars:
        found.append(("new",))
        found.append(("temp",))
        for source in alive:
            found.append(("ref", source))
    for target in alive:
        if node.kinds[target] == "ref":
            for source in alive:
                if source != target:
                    found.append(("set", target, source))
    for index in alive:
        found.append(("read", index))
        found.append(("give", index))
        found.append(("push", index))
    if node.depth < max_depth:
        found.append(("open",))
    if node.depth > 0:
        found.append(("close",))
    return found


def lines_of(moves):
    """The body of the function and, for each move, the line (from 0) of the statement that the
    compiler reports the state at: the statement itself, or the `{` of the block a `}` ends."""
    lines = ["  let total = 0;"]
    at = []
    opened = []
    count = 0
    for move in moves:
        kind = move[0]
        if kind == "open":
            opened.append(len(lines))
            at.append(-1)
            lines.append("  {")
            continue
        if kind == "close":
            at.append(opened.pop())
            lines.append("  }")
            lines.append(kNoise)
            continue
        at.append(len(lines))
        if kind == "new":
            lines.append(f"  const v{count} = made();")
            count += 1
        elif kind == "temp":
            lines.append(f"  let v{count} = same(made());")
            count += 1
        elif kind == "ref":
            lines.append(f"  let v{count} = same(v{move[1]});")
            count += 1
        elif kind == "set":
            lines.append(f"  v{move[1]} = same(v{move[2]});")
        elif kind == "read":
            lines.append(f"  total += count(v{move[1]});")
        elif kind == "give":
            lines.append(f"  total += consume(v{move[1]});")
        elif kind == "push":
            lines.append(f"  v{move[1]}.push(new Doc(\"p\"));")
        lines.append(kNoise)
    for _ in opened:
        lines.append("  }")
    lines.append("  return total;")
    return lines, at


def child_of(node, move):
    kinds = list(node.kinds)
    scopes = list(node.scopes)
    dirty = [set(tags) for tags in node.dirty]
    depth = node.depth
    kind = move[0]
    if kind in ("new", "temp", "ref"):
        kinds.append("own" if kind == "new" else "ref")
        scopes.append(depth)
        dirty.append(set())
    elif kind == "set":
        dirty[move[1]] = set()
    elif kind in ("give", "push"):
        tag = "m" if kind == "give" else "w"
        for index in range(len(kinds)):
            loans = node.state.get(f"v{index}", ("", []))[1]
            if any(root_of(loan) == f"v{move[1]}" for loan in loans):
                dirty[index].add(tag)
    elif kind == "open":
        depth += 1
    elif kind == "close":
        scopes = [-1 if scope == depth else scope for scope in scopes]
        depth -= 1
    return Node(node.moves + [move], kinds, scopes, depth, dirty, dict(node.state))


kState = re.compile(r"^.*?:(\d+):\d+: hint state ?(.*)$")
kError = re.compile(r"^.*?:(\d+):\d+: error ?(TZ\d+)?:? ?(.*)$")


def parsed_state(text):
    names = []
    raw = {}
    for token in text.split():
        if ":" not in token:
            continue
        name, rest = token.split(":", 1)
        parts = rest.split(">")
        names.append(name)
        raw[name] = (parts[0], parts[1:])
    state = {}
    for name, (flags, loans) in raw.items():
        named = []
        for loan in loans:
            match = re.match(r"^(-?\d+)(.*)$", loan)
            root = int(match.group(1))
            target = names[root] if 0 <= root < len(names) else "x"
            named.append(target + match.group(2))
        state[name] = (flags, named)
    return state


def checked(children):
    """Checks every child in one file. Returns for each: ("ok", state) or ("error", code, text)."""
    text = [kHead]
    spans = []
    line = kHead.count("\n")
    for index, child in enumerate(children):
        body, at = lines_of(child.moves)
        start = line + 1
        text.append(f"function p{index}(): int {{\n" + "\n".join(body) + "\n}\n\n")
        spans.append((start, start + len(body), start + 1 + at[-1]))
        line += len(body) + 3
    text.append("console.log(0);\n")
    path = os.path.join(kOut, "check.tz")
    open(path, "w", encoding="utf-8", newline="").write("".join(text))
    done = subprocess.run([exe, "types", "check.tz", "--ownership", "--quiet", "--states"], cwd=kOut,
                          capture_output=True)
    output = (done.stdout + done.stderr).decode("utf8", "replace").replace("\r\n", "\n").split("\n")
    states = {}
    errors = {}
    for row in output:
        match = kState.match(row)
        if match:
            states[int(match.group(1))] = match.group(2)
            continue
        match = kError.match(row)
        if match:
            errors.setdefault(int(match.group(1)), (match.group(2) or "error", match.group(3)))
    results = []
    for start, end, last in spans:
        found = [errors[number] for number in range(start, end + 1) if number in errors]
        if found:
            results.append(("error", found[0][0], found[0][1]))
        elif last not in states:
            results.append(("error", "no-state", ""))
        else:
            results.append(("ok", parsed_state(states[last])))
    return results


def ran(children):
    """Builds the accepted children and runs each in its own process. Returns for each the
    reason it failed, or None."""
    functions = []
    for index, child in enumerate(children):
        body, _ = lines_of(child.moves)
        functions.append(f"function p{index}(): int {{\n" + "\n".join(body) + "\n}\n\n")
    picks = "".join(f"  if (wanted == \"p{index}\") {{\n    console.log(p{index}());\n  }}\n"
                    for index in range(len(children)))
    program = ("import { readLine } from \"tz:io\";\n\n" + kHead + "".join(functions) +
               "function main(): void {\n  const wanted = readLine() ?? \"\";\n\n" + picks + "}\n\nmain();\n")
    every = "".join(f"console.log(p{index}());\n" for index in range(len(children)))
    open(os.path.join(kOut, "run.tz"), "w", encoding="utf-8", newline="").write(program)
    open(os.path.join(kOut, "run.ts"), "w", encoding="utf-8", newline="").write(kHead + "".join(functions) + every)
    target = os.path.join(kOut, "run.exe")
    if os.path.exists(target):
        os.remove(target)
    built = subprocess.run([exe, "build", "--check-counts", "-o", target, "run.tz"], cwd=kOut, capture_output=True)
    if not os.path.exists(target):
        text = (built.stdout + built.stderr).decode("utf8", "replace").strip().splitlines()
        first = next((row for row in text if "error" in row), text[0] if text else "")
        return [f"build: {first[:160]}"] * len(children)
    wanted = subprocess.run(["node", "run.ts"], cwd=kOut, capture_output=True)
    expected = wanted.stdout.decode("utf8", "replace").split()
    if len(expected) != len(children):
        note = wanted.stderr.decode("utf8", "replace").strip().splitlines()
        return [f"node: {note[-1][:160] if note else 'no output'}"] * len(children)
    env = dict(os.environ)
    env["TZ_CHECK_LEAKS"] = "1"
    results = []
    for index in range(len(children)):
        try:
            one = subprocess.run([target], cwd=kOut, input=f"p{index}\n".encode(), capture_output=True,
                                 timeout=20, env=env)
        except subprocess.TimeoutExpired:
            results.append("run: timeout")
            continue
        out = one.stdout.decode("utf8", "replace").strip()
        err = one.stderr.decode("utf8", "replace").strip()
        if one.returncode != 0:
            results.append(f"run: exit {one.returncode}: {err.splitlines()[0][:120] if err else ''}")
        elif "leaked" in err:
            results.append(f"run: {err.splitlines()[-1][:120]}")
        elif out != expected[index]:
            results.append(f"run: prints {out}, node prints {expected[index]}")
        else:
            results.append(None)
    return results


def shown(moves):
    body, _ = lines_of(moves)
    return "\n".join(body)


started = time.time()
root = Node([], [], [], 0, [], {})
expanded = {root.key()}
frontier = [root]
pairs = 0
accepted = 0
rejected = {}
holes = []
levels = []
programs_run = 0

for level in range(1, max_levels + 1):
    children = []
    structural = []
    for node in frontier:
        for move in moves_from(node):
            child = child_of(node, move)
            if move[0] == "open":
                structural.append(child)
            else:
                children.append(child)
    pairs += len(children) + len(structural)
    next_frontier = []
    for child in structural:
        key = child.key()
        if key not in expanded:
            expanded.add(key)
            next_frontier.append(child)
    passed = []
    for begin in range(0, len(children), kBatch * 4):
        part = children[begin:begin + kBatch * 4]
        for child, result in zip(part, checked(part)):
            if result[0] == "ok":
                child.state = result[1]
                passed.append(child)
            else:
                rejected[result[1]] = rejected.get(result[1], 0) + 1
    accepted += len(passed)
    for begin in range(0, len(passed), kBatch):
        part = passed[begin:begin + kBatch]
        programs_run += len(part)
        for child, why in zip(part, ran(part)):
            if why is not None:
                holes.append((child, why))
                continue
            key = child.key()
            if key not in expanded:
                expanded.add(key)
                next_frontier.append(child)
    levels.append((level, len(frontier), len(children) + len(structural), len(passed), len(next_frontier)))
    print(f"level {level}: from {len(frontier)} positions, {len(children) + len(structural)} pairs, "
          f"{len(passed)} accepted, {len(next_frontier)} new positions, holes {len(holes)}, "
          f"{time.time() - started:.0f} s", flush=True)
    frontier = next_frontier
    if not frontier:
        break

spent = time.time() - started
report = [f"variables {max_vars}, block depth {max_depth}, levels walked {len(levels)} of {max_levels}",
          f"positions {len(expanded)}, pairs {pairs}, accepted {accepted}, rejected {sum(rejected.values())}, "
          f"holes {len(holes)}",
          f"left in the queue {len(frontier)} (0 means the walk is complete)",
          f"time {spent:.0f} s, {1000 * spent / max(pairs, 1):.0f} ms for a pair", ""]
report.append("level: positions walked from, pairs, accepted, new positions")
for row in levels:
    report.append(f"  {row[0]}: {row[1]}, {row[2]}, {row[3]}, {row[4]}")
report.append("")
report.append("rejected, by code")
for code, count in sorted(rejected.items(), key=lambda item: -item[1]):
    report.append(f"  {count} {code}")
report.append("")
report.append("holes")
seen_reasons = {}
for number, (child, why) in enumerate(holes):
    seen_reasons[why.split(":")[0] + ":" + why.split(":")[1][:30]] = seen_reasons.get(
        why.split(":")[0] + ":" + why.split(":")[1][:30], 0) + 1
    name = f"hole{number}.tz"
    body = shown(child.moves)
    open(os.path.join(kOut, name), "w", encoding="utf-8", newline="").write(
        kHead + "function probe(): int {\n" + body + "\n}\n\nconsole.log(probe());\n")
    report.append(f"  {name}: {why}")
    report.append("    " + " | ".join(row.strip() for row in body.split("\n") if row != kNoise))
open(os.path.join(kOut, "report.txt"), "w", encoding="utf-8").write("\n".join(report) + "\n")
print("\n".join(report[:5]))
for reason, count in sorted(seen_reasons.items(), key=lambda item: -item[1]):
    print(f"  {count} holes: {reason}")
sys.exit(1 if holes else 0)
