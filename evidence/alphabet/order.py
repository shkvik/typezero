"""The groups of moves in the order the pipeline walks them, and what each is walked with.

A walk with every group at once grows too fast: with the five groups up to `switch` it
takes an hour, and each further group would multiply that. So the groups after `switch`
are walked to the end with the first two only (kBase): code that goes one way.

What such a group does inside a branch, a loop or a `switch`, and next to the other
groups, is walked in short programs only: a walk that stops at a given length. One such
walk takes the group with the first five, another takes the groups after `switch` all
together with the first two, and the last one takes every group at once.
"""

from alphabet.groups.straight import kStraight
from alphabet.groups.owners import kOwners
from alphabet.groups.branches import kBranches
from alphabet.groups.loops import kLoops
from alphabet.groups.switch import kSwitch
from alphabet.groups.elements import kElements
from alphabet.groups.fields import kFields
from alphabet.groups.closures import kClosures
from alphabet.groups.edges import kEdges
from alphabet.groups.globals import kGlobals
from alphabet.groups.values import kValues
from alphabet.groups.calls import kCalls
from alphabet.groups.declared import kDeclared
from alphabet.groups.callbacks import kCallbacks
from alphabet.groups.methods import kMethods
from walk.group import Group

kGroups: tuple[Group, ...] = (
    kStraight,
    kOwners,
    kBranches,
    kLoops,
    kSwitch,
    kElements,
    kFields,
    kClosures,
    kEdges,
    kGlobals,
    kValues,
    kCalls,
    kDeclared,
    kCallbacks,
    kMethods,
)

kBase = 2
kTogether = 5


def walked_with(name: str) -> tuple[Group, ...]:
    """The groups the group with the name is walked with, itself the last one."""
    names = [group.name for group in kGroups]
    place = names.index(name)
    if place < kTogether:
        return kGroups[: place + 1]
    return kGroups[:kBase] + (kGroups[place],)


def mixed_with(name: str) -> tuple[Group, ...]:
    """The groups a group after `switch` is walked with in short programs: the first
    five, itself the last one."""
    names = [group.name for group in kGroups]
    return kGroups[:kTogether] + (kGroups[names.index(name)],)


def late() -> tuple[Group, ...]:
    """The groups after `switch`."""
    return kGroups[kTogether:]


def late_together() -> tuple[Group, ...]:
    """The groups after `switch` all at once, with the first two."""
    return kGroups[:kBase] + late()
