"""Builds the solutions and runs each one on the official tests of its problem.

    python bench/algorithms/run.py [--lang tz,rust,go,node,cpp,blood,rattle] [--debug] [topic or problem ...]

Without --lang only tz is checked. The compilers are taken from PATH; TZ_EXE, CXX, BLOOD_EXE and RATTLE_HOME (the
folder with build/rattle and library) name others. Rattle works only on Linux."""
import json
import os
import sys
from concurrent.futures import ThreadPoolExecutor

import languages
from checkers import CHECKERS

HERE = os.path.dirname(os.path.abspath(__file__))
SECONDS = int(os.environ.get("TEST_SECONDS", "40"))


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


def check(problem, language, is_debug):
    name = os.path.basename(problem)
    source = os.path.join(HERE, problem, languages.FILES[language])
    if language == "tz" and os.path.exists(os.path.join(HERE, problem, "program.tz")):
        source = os.path.join(HERE, problem, "program.tz")
    elif os.path.exists(os.path.join(HERE, problem, "program.tz")) or not os.path.exists(source):
        return problem, language, None, ""
    command, text = languages.build(language, name, source, is_debug)
    if not command:
        return problem, language, 0, "not built\n" + text[:1500]
    with open(os.path.join(HERE, problem, "cases.json"), encoding="utf8") as file:
        cases = json.load(file)
    for number, case in enumerate(cases, 1):
        done = languages.run(command, case["input"], SECONDS)
        if not done:
            return problem, language, number - 1, f"test {number}: longer than {SECONDS} s"
        code, said, error = done
        if name in CHECKERS:
            good = CHECKERS[name](case["input"], case["output"], said)
        else:
            good = is_same(case["output"].split(), said.split())
        if code != 0 or not good:
            return problem, language, number - 1, (
                f"test {number}: exit {code}, input {case['input'][:150]!r}, "
                f"wanted {case['output'][:100]!r}, said {said[:100]!r} {error[:300]}")
    languages.remove(command)
    return problem, language, len(cases), ""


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
    words = sys.argv[1:]
    chosen = ["tz"]
    if "--lang" in words:
        place = words.index("--lang")
        chosen = words[place + 1].split(",")
        del words[place:place + 2]
    is_debug = "--debug" in words
    problems = find([word for word in words if word != "--debug"])
    for language in chosen:
        languages.prepare(language)
    tasks = [(problem, language) for problem in problems for language in chosen]
    with ThreadPoolExecutor(min(12, os.cpu_count() or 4)) as pool:
        results = list(pool.map(lambda task: check(*task, is_debug), tasks))
    is_bad = False
    for language in chosen:
        own = [result for result in results if result[1] == language and result[2] is not None]
        bad = [result for result in own if result[3]]
        is_bad = is_bad or bool(bad)
        for problem, _, _, text in bad:
            print(f"{problem} ({language}): {text}")
        print(f"{language}: {len(own) - len(bad)} of {len(own)} problems right, "
              f"{sum(result[2] for result in own)} tests")
    sys.exit(1 if is_bad else 0)


if __name__ == "__main__":
    main()
