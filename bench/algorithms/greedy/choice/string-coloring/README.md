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

## Approach

- **Technique:** greedy split into two non-decreasing sequences.
- **Complexity:** O(n).
- **Data:** the last letter of each color.

The steps and the data are the same in all the languages. What differs:

- tz and Node compare one-letter strings: their `for...of` gives strings. The other languages compare
  letters as numbers.
- The answer is built with `+=` in tz and Node, in a buffer in the other languages.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 2291 | 434 | 413 | 1746 | 355 | 423 | 152 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 292. How it was
measured: see the [common README](../../../README.md).
