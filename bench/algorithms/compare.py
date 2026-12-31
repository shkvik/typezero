"""Compares the time and the memory of the complete programs in several languages.

    python bench/algorithms/compare.py find [--lang tz,rust,go,node,cpp,blood] [topic or problem ...]
    python bench/algorithms/compare.py measure [--lang tz,rust,go,node,cpp,blood] [--limit 100] [--find] [--new]
                                               [topic or problem ...]

`find` checks every program on all the tests and writes how long each test took. It runs many programs at once, so
these times only show where the work is. `measure` takes for each problem the test that is the longest in the middle
language, skips the problems where it is shorter than the limit in milliseconds, and runs the programs on it one at a
time, five times each. The memory is the most that the program held at once, in the same runs. With `--find` it does
the work of `find` on the way, with `--new` it leaves out the problems that have a result. The files are in
build/codeforces: tests.json and compared.json, or those named in the variables TESTS_FILE and COMPARED_FILE. The
compilers are found as in run.py."""
import json
import os
import statistics
import sys
from concurrent.futures import ThreadPoolExecutor

import languages
from checkers import CHECKERS
from run import HERE, SECONDS, find, is_same

TESTS_FILE = os.environ.get("TESTS_FILE") or os.path.join(languages.OUT, "tests.json")
COMPARED_FILE = os.environ.get("COMPARED_FILE") or os.path.join(languages.OUT, "compared.json")
ROUNDS = 5
BATCH = 48


def read(path):
    if not os.path.exists(path):
        return {}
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
    """The time in milliseconds and the memory in megabytes of one run, or none if the answer is wrong."""
    done = languages.run_measured(command, case["input"], SECONDS)
    if not done or done[0] != 0:
        return None
    check = CHECKERS.get(os.path.basename(problem))
    if check:
        good = check(case["input"], case["output"], done[1])
    else:
        good = is_same(case["output"].split(), done[1].split())
    return done[3:] if good else None


def time_tests(problem, language, command):
    """The time of every test, or none if an answer is wrong."""
    if not command:
        return None
    cases = read(os.path.join(HERE, problem, "cases.json"))
    # The first start of a new program is slow, so it is not counted.
    run(problem, command, cases[0])
    runs = [run(problem, command, case) for case in cases]
    if None in runs:
        print(f"{problem} ({language}): test {runs.index(None) + 1} is wrong", flush=True)
        return None
    return [round(spent, 1) for spent, _ in runs]


def batches(problems, chosen, pool):
    """Builds the programs of some problems at once, gives them and removes them."""
    for start in range(0, len(problems), BATCH):
        batch = problems[start:start + BATCH]
        tasks = [(problem, language) for problem in batch for language in chosen]
        commands = dict(zip(tasks, pool.map(lambda task: build(*task), tasks)))
        yield batch, commands
        for command in commands.values():
            if command:
                languages.remove(command)


def find_tests(commands, pool):
    tasks = list(commands)
    found = {}
    for (problem, language), times in zip(tasks, pool.map(lambda task: time_tests(*task, commands[task]), tasks)):
        found.setdefault(problem, {})[language] = times
    write(TESTS_FILE, read(TESTS_FILE) | found)
    return found


def find_all(problems, chosen, pool):
    found = {}
    for _, commands in batches(problems, chosen, pool):
        found |= find_tests(commands, pool)
    for language in chosen:
        good = [times[language] for times in found.values() if times[language]]
        print(f"{language}: {len(good)} of {len(found)} problems right, {sum(map(len, good))} tests")


def heaviest(times):
    """The test that is the longest in the middle language, and this time."""
    rows = [row for row in times.values() if row]
    middles = [statistics.median(row[test] for row in rows) for test in range(min(map(len, rows)))]
    return middles.index(max(middles)), max(middles)


def measure(problems, chosen, limit, is_finding, pool):
    found = read(TESTS_FILE)
    compared = {}
    if not is_finding:
        problems = [problem for problem in problems if problem in found and heaviest(found[problem])[1] >= limit]
    for batch, commands in batches(problems, chosen, pool):
        if is_finding:
            found |= find_tests(commands, pool)
        for problem in batch:
            own = {language: commands[problem, language] for language in chosen}
            if None in own.values() or None in found[problem].values() or heaviest(found[problem])[1] < limit:
                continue
            result = measure_one(problem, own, heaviest(found[problem])[0])
            if result and statistics.median(map(statistics.median, result["times"].values())) >= limit:
                compared[problem] = result
                show(problem, result)
        write(COMPARED_FILE, read(COMPARED_FILE) | compared)
    for kind in ("times", "memory"):
        summarize(kind, compared.values(), chosen)


def measure_one(problem, commands, test):
    case = read(os.path.join(HERE, problem, "cases.json"))[test]
    runs = {language: [] for language in commands}
    for command in commands.values():
        run(problem, command, case)
    for _ in range(ROUNDS):
        for language, command in commands.items():
            runs[language].append(run(problem, command, case))
    failed = [language for language, own in runs.items() if None in own]
    if failed:
        print(f"{problem} test {test + 1}: no right answer in time from {', '.join(failed)}", flush=True)
        return None
    return {"test": test + 1, "times": {language: [spent for spent, _ in own] for language, own in runs.items()},
            "memory": {language: [peak for _, peak in own] for language, own in runs.items()}}


def show(problem, result):
    print(f"{problem} test {result['test']}: " + ", ".join(
        f"{language} {statistics.median(own):.0f} ms {statistics.median(result['memory'][language]):.1f} MB"
        for language, own in result["times"].items()), flush=True)


def summarize(kind, rows, chosen):
    first = chosen[0]
    for language in chosen[1:]:
        shares = [statistics.median(row[kind][language]) / statistics.median(row[kind][first]) for row in rows]
        if shares:
            print(f"{kind}, {language}: {statistics.geometric_mean(shares):.2f} of {first} on {len(shares)} problems")


def main():
    words = sys.argv[1:]
    options = {"--lang": "tz,rust,go,node,cpp,blood", "--limit": "100"}
    for name in options:
        if name in words:
            place = words.index(name)
            options[name] = words[place + 1]
            del words[place:place + 2]
    flags = [word for word in words if word in ("--find", "--new")]
    words = [word for word in words if word not in flags]
    if not words or words[0] not in ("find", "measure"):
        sys.exit(__doc__)
    chosen = options["--lang"].split(",")
    # The programs of the ten problems with program.tz only hold a function.
    problems = [problem for problem in find(words[1:])
                if not os.path.exists(os.path.join(HERE, problem, "program.tz"))]
    if "--new" in flags:
        compared = read(COMPARED_FILE)
        problems = [problem for problem in problems if problem not in compared]
    for language in chosen:
        languages.prepare(language)
    with ThreadPoolExecutor(min(12, os.cpu_count() or 4)) as pool:
        if words[0] == "find":
            find_all(problems, chosen, pool)
        else:
            measure(problems, chosen, float(options["--limit"]), "--find" in flags, pool)


if __name__ == "__main__":
    main()
