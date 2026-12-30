# Guess the Tree

[Codeforces 429/C](https://codeforces.com/problemset/problem/429/C), rating 2300. Trees, exhaustive search.

## Problem

For each node of a tree the size of its subtree is known. Every node that is not a leaf has at least
two children. Can such a tree exist? There are at most 24 nodes.

Input:

```
4
1 1 1 4
```

Output:

```
YES
```

## Solution

More than half of the nodes of such a tree are leaves, so there are at most eleven others. They are
placed from the largest to the smallest, trying every parent, and at the end it is checked that
every node has enough children.

## Notes

Recursion and small arrays that grow and shrink.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 633 | 402 | 487 | 976 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
