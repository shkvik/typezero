"""The rules of the ownership check whose answer depends on the order of statements.

The walk has to reach every one of them. The other rules of the check are about
declarations; ordinary tests cover them.

TZ4007 ("use a value while something changes it") is not here: the compiler has the code
and the message, but nothing reports it (checked on 29.11.2026).
"""

kRules: dict[str, str] = {
    "TZ4004": "use a value that was given away",
    "TZ4005": "give a value away inside a loop",
    "TZ4006": "change a value while something looks at it",
    "TZ4008": "give away a value that is only lent",
    "TZ4009": "keep a borrow",
    "TZ4010": "keep a parameter that is only lent",
    "TZ4011": "pass a value to be changed and once more in the same call",
    "TZ4012": "return a part of another value as a value of its own",
    "TZ4013": "return a borrow of another source than the one named",
    "TZ4015": "return a new value as a borrow",
    "TZ4016": "a kept callback uses a let",
    "TZ4017": "a kept callback uses this",
    "TZ4018": "a kept callback uses a borrow",
    "TZ4021": "change a value lent for reading",
    "TZ4022": "change an array while for...of goes over it",
    "TZ4023": "change a readonly array",
    "TZ4024": "give away a module constant",
    "TZ4025": "give away an element of an array",
    "TZ4029": "take a value that has no empty value to leave",
    "TZ4032": "free with 'using' an item the array still owns",
    "TZ4033": "replace or take on a new value, not on a place",
    "TZ4037": "pass a copied value to be changed",
    "TZ4038": "pass a value to be changed as a wider type",
    "TZ4044": "clone a value that cannot be copied",
    "TZ4047": "pass a changeable value as a copy type",
    "TZ4048": "pass copied values as values with one owner",
    "TZ4049": "replace the value of a static field",
    "TZ4050": "give away what a static field holds",
    "TZ4051": "return a borrow of a static field",
    "TZ4054": "a call changes a static field that is looked at",
    "TZ4055": "return a borrow of a module constant",
    "TZ4059": "read a borrow after the block of its target has ended",
    "TZ4060": "change a value the statement has read and still uses",
    "TZ4061": "give a part of a module value to a function that looks at that value",
    "TZ4062": "read a variable before it has a value",
    "TZ4064": "give a module value to read to a function that changes it",
    "TZ4065": "read a constant that looks into a value after that value has changed",
    "TZ4066": "call a function that reads such a constant after the value has changed",
    "TZ4067": "call a function before a constant it reads, in another file, has a value",
    "TZ4068": "read such a constant in a function written before it",
    "TZ4069": "free a value whose dispose changes what is looked at",
}
