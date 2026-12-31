# Bear and Compressing

[Codeforces 653/B](https://codeforces.com/problemset/problem/653/B), rating 1300. Strings, dynamic programming.

## Problem

There are operations of the form "replace the first two letters of a string with one", for example
`ab → a`. Only the letters from `a` to `f` are used. How many strings of length `n` can be turned
into `a` by such operations?

Input:

```
3 5
ab a
cc c
ca a
ee c
ff d
```

Output:

```
4
```

## Solution

Count from the end: for each letter keep the number of strings that start with it and can be reduced
to `a`. Each step makes the strings one letter longer.

## Approach

- **Technique:** dynamic programming: the state is the first letter, one layer per length.
- **Complexity:** O(n·q).
- **Data:** two hash maps from a letter to a count, a new one for every layer; one read of each map
  and one write per operation.

The steps and the data are the same in all the languages. What differs:

- The hash map is the standard one of each language: `Map` in tz, Node and Blood, `map`,
  `HashMap`, `std::unordered_map`. They hash strings in different ways.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 415 | 850 | 800 | 402 | 445 | 474 | 295 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 694. How it was
measured: see the [common README](../../README.md).
