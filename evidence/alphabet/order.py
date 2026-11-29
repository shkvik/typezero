"""The groups of moves in the order the pipeline walks them."""

from alphabet.groups.straight import kStraight
from alphabet.groups.owners import kOwners
from alphabet.groups.loops import kLoops
from alphabet.groups.switch import kSwitch
from alphabet.groups.branches import kBranches
from alphabet.groups.elements import kElements
from alphabet.groups.fields import kFields
from alphabet.groups.closures import kClosures
from alphabet.groups.edges import kEdges
from alphabet.groups.globals import kGlobals
from alphabet.groups.values import kValues
from walk.group import Group

kGroups: tuple[Group, ...] = (
    kStraight,
    kOwners,
    kLoops,
    kSwitch,
    kBranches,
    kElements,
    kFields,
    kClosures,
    kEdges,
    kGlobals,
    kValues,
)
