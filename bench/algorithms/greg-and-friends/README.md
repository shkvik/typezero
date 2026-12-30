# Greg and Friends

[Codeforces 295/C](https://codeforces.com/problemset/problem/295/C), rating 2100. Graphs.

## Problem

People who weigh 50 or 100 kg cross a river in a boat that holds `k` kg. The boat cannot move
without a person in it. What is the smallest number of rides that takes everyone across, and in how
many ways can it be done? The number of ways is taken modulo 1,000,000,007.

Input:

```
3 100
50 50 100
```

Output:

```
5
2
```

## Solution

A state is how many people of each weight are on this bank and where the boat is. The states are
visited breadth-first, and the ways are counted along with the rides: in how many ways the people
for the boat can be chosen.

## Notes

A `Map` with string keys is read and written on every step, and the keys are built anew each time.
In Node products of large numbers go through `BigInt`.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 500 | 892 | 393 | 421 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
