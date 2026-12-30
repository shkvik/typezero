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

## Notes

A large array of numbers with scattered access. The measured time also includes turning the answer
into text.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 2543 | 2924 | 2381 | 4480 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
