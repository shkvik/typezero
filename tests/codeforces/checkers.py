"""Checks for the problems with several right answers: each takes the input, the official answer and the answer
of the program, and says whether the program is right."""
from math import isqrt


def is_colored(given, wanted, said):
    """string-coloring-easy-version: letters of one color never swap, so they must already be in order."""
    text, lines = given.split()[1], said.split()
    if wanted.split()[0] == "NO" or lines[:1] != ["YES"]:
        return lines == wanted.split()
    colors = lines[1] if len(lines) == 2 else ""
    parts = [[letter for letter, color in zip(text, colors) if color == one] for one in "01"]
    return len(colors) == len(text) and all(part == sorted(part) for part in parts)


def is_beaten(given, wanted, said):
    """plus-and-square-root: plays the game with the given numbers of presses."""
    number, presses = 2, [int(word) for word in said.split()]
    for level, times in enumerate(presses, 1):
        number += times * level
        root = isqrt(number)
        if not 0 <= times <= 10**18 or root * root != number or root % (level + 1) != 0:
            return False
        number = root
    return len(presses) == int(given)


def is_beautiful(given, wanted, said):
    """set-of-strings: the parts make the string, and their first letters are different."""
    count, text = given.split()
    lines = said.split()
    if wanted.split()[0] == "NO" or lines[:1] != ["YES"]:
        return lines == wanted.split()
    parts = lines[1:]
    return len(parts) == int(count) and "".join(parts) == text and len({part[0] for part in parts}) == len(parts)


def is_obtained(given, wanted, said):
    """obtaining-the-string: makes the given swaps."""
    _, start, goal = given.split()
    words = [int(word) for word in said.split()]
    if wanted.split() == ["-1"] or words == [-1]:
        return words == [-1] and wanted.split() == ["-1"]
    letters = list(start)
    if len(words) != words[0] + 1 or words[0] > 10000:
        return False
    for place in words[1:]:
        letters[place - 1], letters[place] = letters[place], letters[place - 1]
    return "".join(letters) == goal


CHECKERS = {
    "string-coloring-easy-version": is_colored,
    "plus-and-square-root": is_beaten,
    "set-of-strings": is_beautiful,
    "obtaining-the-string": is_obtained,
}
