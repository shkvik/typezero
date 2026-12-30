# String Coloring (easy version)

[Codeforces 1296/E1](https://codeforces.com/problemset/problem/1296/E1), rating 1800. Greedy.

## Problem

The letters of a string are painted in two colors. Neighboring letters of different colors may be
swapped. Is there a coloring that lets the string be sorted? If so, return the coloring, otherwise
return an empty string.

Input:

```
abacbecfd
```

Output:

```
001010101
```

## Solution

Letters of one color never change places, so they must already be in order. Remember the last letter
of each color and give a new letter the first color that fits. If neither fits, there is no
coloring.

## Notes

The weakest spot of tz among the ten problems: the comparison `letter >= last` compares whole
strings. Go and Rust compare letters as numbers, but Node works with strings too, and it is faster
than tz.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 2291 | 434 | 413 | 1746 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
