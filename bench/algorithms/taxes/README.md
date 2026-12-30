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

## Notes

Almost all the time goes into checking whether a number is prime: a long loop with a remainder.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 426 | 402 | 530 | 491 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
