# PolandBall and Polygon

[Codeforces 755/D](https://codeforces.com/problemset/problem/755/D), rating 2000. Data structures.

## Problem

In a polygon with `n` vertices `n` segments are drawn: each next one starts where the previous one
ended and leads `k` vertices further. Into how many parts is the polygon divided after each segment?
Here `n` is up to a million.

Input:

```
5 2
```

Output:

```
2 3 5 8 11
```

## Solution

A new segment adds as many parts as the number of earlier segments it crosses, plus one. The number
of crossings is the sum of segment ends between two vertices, and a Fenwick tree computes it
quickly.

## Approach

- **Technique:** a Fenwick tree with prefix sums.
- **Complexity:** O(n log n).
- **Data:** one array of `n + 1` counters and one array of answers.

The steps and the data are the same in all four languages. What differs:

- Node stores ordinary numbers, the others 64-bit integers.
- tz makes the program check that the array length is not negative, hence one more `if`.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 2543 | 2924 | 2381 | 4480 |

Milliseconds, lower is better. How it was measured: see the [common README](../../README.md).
