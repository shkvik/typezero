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

## Approach

- **Technique:** backtracking: nodes from the largest to the smallest, every possible parent is
  tried.
- **Complexity:** exponential, but at most 11 nodes are placed.
- **Data:** two arrays used as stacks: free places and the number of children.

The steps and the data are the same in all the languages. What differs:

- The recursive function is a closure in tz, Go, Node and C++. In Rust, Rattle and Blood it is a
  function that takes the arrays as parameters: a closure cannot call itself there.
- tz makes the program check an index before writing by it, hence two more conditions.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 633 | 402 | 487 | 976 | 477 | 384 | 451 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 386. How it was
measured: see the [common README](../../../README.md).
