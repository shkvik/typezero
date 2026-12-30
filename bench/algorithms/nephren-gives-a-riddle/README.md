# Nephren gives a riddle

[Codeforces 896/A](https://codeforces.com/problemset/problem/896/A), rating 1700. Finding a place in a huge string.

## Problem

The string `f0` is given, and each next one contains the previous one twice, with additions at the
beginning, in the middle and at the end. Which letter is at place `k` of `fn`? Here `n` is up to
100,000 and `k` is up to 10¹⁸. If the string is shorter, the answer is a dot.

Input:

```
3
1 1
1 2
1 111111111111
```

Output:

```
Wh.
```

## Solution

The string itself is too long to build. Only the lengths are computed, and the search goes down from
`fn` to `f0`, choosing the right piece each time.

## Notes

A long loop with 64-bit numbers and reading a letter by its index. In Node such numbers do not fit
into an ordinary `number`, so `BigInt` is used.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 623 | 396 | 539 | 3181 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
