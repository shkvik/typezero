# Taxes

[Codeforces 735/D](https://codeforces.com/problemset/problem/735/D), rating 1600. Number theory.

## Problem

The tax on an income `n` is the largest divisor of `n` other than `n` itself. The income may be
split into parts, each at least two, and the tax is paid on each part separately. What is the
smallest possible tax?

Input:

```
27
```

Output:

```
3
```

## Solution

The tax on a prime is 1. An even number greater than two is a sum of two primes (Goldbach's
conjecture, verified for numbers of this size), so the tax is 2. For an odd number it is 2 if `n -
2` is prime, and 3 otherwise.

## Approach

- **Technique:** Goldbach's conjecture and trial division up to the square root.
- **Complexity:** O(√n).
- **Data:** integers only.

The steps and the data are the same in all the languages. What differs:

- Node divides ordinary numbers (`double`), the others 64-bit integers.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 426 | 402 | 530 | 491 | 446 | 442 | 509 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 381. How it was
measured: see the [common README](../../../README.md).
