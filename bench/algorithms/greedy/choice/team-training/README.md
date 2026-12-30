# A and B and Team Training

[Codeforces 519/C](https://codeforces.com/problemset/problem/519/C), rating 1300. Greedy.

## Problem

There are `n` experienced members and `m` newbies. A team is one experienced member and two newbies,
or two experienced members and one newbie. What is the largest number of teams?

Input:

```
4 5
```

Output:

```
3
```

## Solution

A team has three people and needs at least one experienced member and one newbie. The answer is the
smallest of `n`, `m` and `(n + m) / 3`.

## Approach

- **Technique:** a closed formula, no loop.
- **Complexity:** O(1).
- **Data:** three integers.

The four versions are the same line by line.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 458 | 409 | 464 | 588 |

Milliseconds, lower is better. How it was measured: see the [common README](../../../README.md).
