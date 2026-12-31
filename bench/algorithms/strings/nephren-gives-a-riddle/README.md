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

## Approach

- **Technique:** descent through the levels by precomputed lengths, the string is never built.
- **Complexity:** O(n) per question.
- **Data:** an array of about 60 lengths, longer ones count as infinite.

The steps and the data are the same in all the languages. What differs:

- 10¹⁸ does not fit into a `number`, so Node uses `BigInt`. The others use 64-bit integers.
- The answer is built with `+=` in tz and Node, in a buffer in the other languages.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 623 | 396 | 539 | 3181 | 391 | 375 | 364 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 312. How it was
measured: see the [common README](../../README.md).
