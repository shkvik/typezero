"""Compares the time of the complete programs in several languages.

    python bench/algorithms/compare.py find [--lang tz,rust,go,node,cpp,blood] [topic or problem ...]
    python bench/algorithms/compare.py measure [--lang tz,rust,go,node,cpp,blood] [--limit 100] [topic or problem ...]

`find` checks every program on all the tests and writes how long each test took. It runs many programs at once, so
these times only show where the work is. `measure` takes for each problem the test that is the longest in the middle
language, skips the problems where it is shorter than the limit in milliseconds, and runs the programs on it one
at a time, five times each. The files are in build/codeforces: tests.json and compared.json, or those named in the
variables TESTS_FILE and COMPARED_FILE. The compilers are found as in run.py."""
import json
import os
import statistics
import sys
import time
from concurrent.futures import ThreadPoolExecutor

import languages
from checkers import CHECKERS
from run import HERE, SECONDS, find, is_same

TESTS_FILE = os.environ.get("TESTS_FILE") or os.path.join(languages.OUT, "tests.json")
COMPARED_FILE = os.environ.get("COMPARED_FILE") or os.path.join(languages.OUT, "compared.json")
ROUNDS = 5


def read(path):
    with open(path, encoding="utf8") as file:
        return json.load(file)


def write(path, value):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf8") as file:
        json.dump(value, file)


def build(problem, language):
    name = os.path.basename(problem)
    command, text = languages.build(language, name, os.path.join(HERE, problem, languages.FILES[language]))
    if not command:
        print(f"{problem} ({language}): not built\n{text[:1500]}", flush=True)
    return command


def run(problem, command, case):
    """The time of one run in milliseconds, or none if the answer is wrong."""
    start = time.perf_counter()
    done = languages.run(command, case["input"], SECONDS)
    spent = (time.perf_counter() - start) * 1000
    if not done or done[0] != 0:
        return None
    check = CHECKERS.get(os.path.basename(problem))
    if check:
        good = check(case["input"], case["output"], done[1])
    else:
        good = is_same(case["output"].split(), done[1].split())
    return spent if good else None


def time_tests(problem, language):
    command = build(problem, language)
    if not command:
        return problem, language, None
    cases = read(os.path.join(HERE, problem, "cases.json"))
    # The first start of a new program is slow, so it is not counted.
    run(problem, command, cases[0])
    times = [run(problem, command, case) for case in cases]
    languages.remove(command)
    if None in times:
        print(f"{problem} ({language}): test {times.index(None) + 1} is wrong", flush=True)
        return problem, language, None
    return problem, language, [round(spent, 1) for spent in times]


def find_tests(problems, chosen):
    tasks = [(problem, language) for problem in problems for language in chosen]
    found = {}
    with ThreadPoolExecutor(min(12, os.cpu_count() or 4)) as pool:
        for problem, language, times in pool.map(lambda task: time_tests(*task), tasks):
            found.setdefault(problem, {})[language] = times
    known = read(TESTS_FILE) if os.path.exists(TESTS_FILE) else {}
    write(TESTS_FILE, known | found)
    for language in chosen:
        good = [times[language] for times in found.values() if times[language]]
        print(f"{language}: {len(good)} of {len(found)} problems right, {sum(map(len, good))} tests")


def heaviest(times):
    """The test that is the longest in the middle language, and this time."""
    rows = [row for row in times.values() if row]
    middles = [statistics.median(row[test] for row in rows) for test in range(min(map(len, rows)))]
    return middles.index(max(middles)), max(middles)


def measure(problems, chosen, limit):
    found = read(TESTS_FILE)
    compared = {}
    for problem in problems:
        if problem not in found:
            continue
        test, middle = heaviest(found[problem])
        commands = {language: build(problem, language) for language in chosen} if middle >= limit else {}
        if not commands or None in commands.values():
            continue
        case = read(os.path.join(HERE, problem, "cases.json"))[test]
        times = {language: [] for language in chosen}
        for command in commands.values():
            run(problem, command, case)
        for _ in range(ROUNDS):
            for language in chosen:
                times[language].append(run(problem, commands[language], case))
        for command in commands.values():
            languages.remove(command)
        compared[problem] = {"test": test + 1, "times": times}
        middles = {language: statistics.median(own) for language, own in times.items()}
        if statistics.median(middles.values()) < limit:
            del compared[problem]
            continue
        print(f"{problem} test {test + 1}: "
              + ", ".join(f"{language} {spent:.0f}" for language, spent in middles.items()), flush=True)
        write(COMPARED_FILE, compared)
    first = chosen[0]
    for language in chosen[1:]:
        shares = [statistics.median(own["times"][language]) / statistics.median(own["times"][first])
                  for own in compared.values()]
        if shares:
            print(f"{language}: {statistics.geometric_mean(shares):.2f} of {first} on {len(shares)} problems")


def main():
    words = sys.argv[1:]
    options = {"--lang": "tz,rust,go,node,cpp,blood", "--limit": "100"}
    for name in options:
        if name in words:
            place = words.index(name)
            options[name] = words[place + 1]
            del words[place:place + 2]
    if not words or words[0] not in ("find", "measure"):
        sys.exit(__doc__)
    chosen = options["--lang"].split(",")
    # The programs of the ten problems with program.tz only hold a function.
    problems = [problem for problem in find(words[1:])
                if not os.path.exists(os.path.join(HERE, problem, "program.tz"))]
    for language in chosen:
        languages.prepare(language)
    if words[0] == "find":
        find_tests(problems, chosen)
    else:
        measure(problems, chosen, float(options["--limit"]))


if __name__ == "__main__":
    main()
