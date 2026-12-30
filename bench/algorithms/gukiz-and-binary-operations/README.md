# GukiZ and Binary Operations

[Codeforces 551/D](https://codeforces.com/problemset/problem/551/D), rating 2100. Combinatorics, matrices.

## Problem

How many arrays of length `n` of numbers less than `2^l` are there in which the ANDs of neighboring
elements, joined with OR, give exactly `k`? The answer is taken modulo `m`. Here `n` and `k` are up
to 10¹⁸.

Input:

```
3 3 2 10
```

Output:

```
9
```

## Solution

Each bit is counted separately. The number of sequences without two ones in a row is a Fibonacci
number, found by fast matrix exponentiation. All other sequences give a one in this bit. The answers
for the bits are multiplied.

## Notes

64-bit multiplication with a remainder and small matrices. In Node everything is computed with
`BigInt`.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 485 | 643 | 411 | 1178 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
