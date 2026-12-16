"""Makes a program that breaks smaller: drops statements while it still breaks.

python evidence/model/reduce.py <tz.exe> <seed> <number of the program> [--ways]

The seed and --ways are those of the comparison that found the program. It breaks
when the compiler accepts it and it fails on the strict heap, or when it is a hole.
"""

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from model.compare import (  # noqa: E402
    Maker, file_codes, for_model, kWork, model_answers, run_accepted, shown_program,
)
from model.writer import Writer  # noqa: E402

kAnswers = 6


def smaller(items: list) -> list[list]:
    """The same statements without one of them, or with a smaller one in its place."""
    found = []
    for at, item in enumerate(items):
        before, after = items[:at], items[at + 1:]
        found.append(before + after)
        match item:
            case ("ite", cond, then, other):
                found.append(before + then + after)
                parts = [("ite", None, then, other)] if cond else []
                parts += [("ite", cond, one, other) for one in smaller(then)]
                parts += [("ite", cond, then, one) for one in smaller(other)]
            case ("scope", name, start, body):
                parts = [("scope", name, start, one) for one in smaller(body)]
            case (("while" | "do") as kind, cond, body):
                parts = [(kind, None, body)] if cond else []
                parts += [(kind, cond, one) for one in smaller(body)]
            case ("for", name, start, cond, step, body):
                parts = [("for", name, start, None, step, body)] if cond else []
                parts += [("for", name, start, cond, None, body)] if step else []
                parts += [("for", name, start, cond, step, one) for one in smaller(body)]
            case _:
                parts = []
        found += [before + [one] + after for one in parts]
    return found


def is_broken(tz: Path, writer: Writer, program: tuple) -> bool:
    folder = kWork / "reduce"
    codes = file_codes(tz, folder, writer, [program], [0], kAnswers)
    if codes[0]:
        return False
    if model_answers([for_model(*program)], kAnswers)[0].split()[1] == "fails":
        return True
    found = run_accepted(tz, folder, writer, [program], [0], kAnswers)
    return bool(found) and not found[0].startswith("not built")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("tz", type=Path)
    parser.add_argument("seed", type=int)
    parser.add_argument("number", type=int)
    parser.add_argument("--ways", action="store_true")
    options = parser.parse_args()

    tz = options.tz.resolve()
    maker = Maker(options.seed)
    programs = [maker.program() for _ in range(options.number + 1)]
    base, count, items = programs[options.number]
    writer = Writer(options.seed, False)
    if options.ways and not is_broken(tz, writer, (base, count, items)):
        print("it breaks only with the ways of its calls; shown as it was found")
        print(shown_program(Writer(options.seed, True), programs, options.number))
        return 1
    if not is_broken(tz, writer, (base, count, items)):
        print("it does not break")
        return 1
    is_shrinking = True
    while is_shrinking:
        is_shrinking = False
        for one in smaller(items):
            if is_broken(tz, writer, (base, count, one)):
                items = one
                is_shrinking = True
                break
    print(shown_program(writer, [(base, count, items)], 0))
    return 0


if __name__ == "__main__":
    sys.exit(main())
