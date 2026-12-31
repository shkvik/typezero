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

## Approach

- **Technique:** fast exponentiation of 2×2 matrices, each bit counted on its own.
- **Complexity:** O(log n + l).
- **Data:** a matrix is an object or a struct of four numbers.

The steps and the data are the same in all the languages. What differs:

- Products up to 10¹⁸ do not fit into a `number`, so Node uses `BigInt`.
- In Blood the multiplication and the power are separate functions that take the modulo.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 485 | 643 | 411 | 1178 | 280 | 672 | 414 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 382. How it was
measured: see the [common README](../../../README.md).
