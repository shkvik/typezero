"""The state the compiler prints after a statement (`tz types --ownership --states`).

The compiler prints `name:flags>root path` for every variable, where root is the number of
the variable a loan looks at. Here the number is turned into the name. After a `return` it
adds the word `dead`: the program cannot come to this point. That is kept under kDead.
"""

import re

State = dict[str, tuple[str, list[str]]]
kDead = "!dead"


def root_of(loan: str) -> str:
    """The name of the variable a loan looks at."""
    match = re.match("^[a-z]+[0-9]*", loan)
    if match is None:
        raise ValueError(f"a loan without a name: {loan}")
    return match.group(0)


def parsed_state(text: str) -> State:
    """Reads one printed state: for each variable its flags and the loans it holds."""
    names: list[str] = []
    raw: State = {}
    dead = False
    for token in text.split():
        if token == "dead":
            dead = True
        if ":" not in token:
            continue
        name, rest = token.split(":", 1)
        parts = rest.split(">")
        names.append(name)
        raw[name] = (parts[0], parts[1:])
    state: State = {}
    for name, (flags, loans) in raw.items():
        named: list[str] = []
        for loan in loans:
            match = re.match("^(-?[0-9]+)(.*)$", loan)
            if match is None:
                raise ValueError(f"a loan without a number: {loan}")
            root = int(match.group(1))
            target = names[root] if 0 <= root < len(names) else "x"
            named.append(target + match.group(2))
        state[name] = (flags, named)
    if dead:
        state[kDead] = ("", [])
    return state
