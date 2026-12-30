"""Builds the solutions with tz and runs each one on the official tests of its problem.

    python bench/algorithms/run.py [--debug] [topic or problem ...]"""
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

from checkers import CHECKERS

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
OUT = os.path.join(ROOT, "build", "codeforces")
TZ = os.environ.get("TZ_EXE") or os.path.join(ROOT, "build", "bin", "tz.exe")
SECONDS = 40


def is_same(wanted, said):
    if wanted == said:
        return True
    if len(wanted) != len(said):
        return False
    for right, word in zip(wanted, said):
        if right == word:
            continue
        try:
            if "." not in right and "." not in word:
                return False
            if abs(float(right) - float(word)) > 1e-6 * max(1, abs(float(right))):
                return False
        except ValueError:
            return False
    return True


def check(problem, options):
    name = os.path.basename(problem)
    exe = os.path.abspath(os.path.join(OUT, name + ".exe"))
    source = os.path.join(HERE, problem, "program.tz")
    if not os.path.exists(source):
        source = os.path.join(HERE, problem, "main.tz")
    if os.path.exists(exe):
        os.remove(exe)
    built = subprocess.run([TZ, "build", *options, "-o", exe, source], stdin=subprocess.DEVNULL,
                           capture_output=True, text=True, encoding="utf8")
    if not os.path.exists(exe):
        return problem, 0, "not built\n" + (built.stdout + built.stderr)[:1500]
    with open(os.path.join(HERE, problem, "cases.json"), encoding="utf8") as file:
        cases = json.load(file)
    for number, case in enumerate(cases, 1):
        try:
            done = subprocess.run([exe], input=case["input"].encode(), capture_output=True, timeout=SECONDS)
        except subprocess.TimeoutExpired:
            return problem, number - 1, f"test {number}: longer than {SECONDS} s"
        said = done.stdout.decode("utf8", "replace")
        if name in CHECKERS:
            good = CHECKERS[name](case["input"], case["output"], said)
        else:
            good = is_same(case["output"].split(), said.split())
        if done.returncode != 0 or not good:
            error = done.stderr.decode("utf8", "replace")[:300]
            return problem, number - 1, (f"test {number}: exit {done.returncode}, input {case['input'][:150]!r}, "
                                         f"wanted {case['output'][:100]!r}, said {said[:100]!r} {error}")
    os.remove(exe)
    return problem, len(cases), ""


def find(words):
    """The problems of the given topics, or those with the given names; all of them without words."""
    problems = sorted(os.path.relpath(folder, HERE).replace(os.sep, "/")
                      for folder, _, files in os.walk(HERE) if "cases.json" in files)
    if not words:
        return problems
    found = set()
    for word in words:
        word = word.strip("/")
        own = [problem for problem in problems if (problem + "/").startswith(word + "/")]
        own = own or [problem for problem in problems if os.path.basename(problem) == word]
        if not own:
            sys.exit(f"no topic and no problem is called {word}")
        found.update(own)
    return sorted(found)


def main():
    words = [word for word in sys.argv[1:] if word != "--debug"]
    options = ["--check-counts"] if "--debug" in sys.argv else ["-O"]
    problems = find(words)
    os.makedirs(OUT, exist_ok=True)
    with ThreadPoolExecutor(min(12, os.cpu_count() or 4)) as pool:
        results = list(pool.map(lambda problem: check(problem, options), problems))
    bad = [result for result in results if result[2]]
    for problem, _, text in bad:
        print(f"{problem}: {text}")
    print(f"{len(problems) - len(bad)} of {len(problems)} problems right, {sum(result[1] for result in results)} tests")
    sys.exit(1 if bad else 0)


main()
