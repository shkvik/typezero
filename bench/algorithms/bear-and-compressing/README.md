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

## Notes

Small `Map`s with string keys are created, read and written at every step.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 415 | 850 | 800 | 402 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
