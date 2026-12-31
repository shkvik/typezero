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

## Approach

- **Technique:** breadth-first search over the states, the ways are counted with binomial
  coefficients.
- **Complexity:** O(a²·b²) for `a` light and `b` heavy people.
- **Data:** a queue, two hash maps with string keys (rides and ways), Pascal's triangle.

The steps and the data are the same in all the languages. What differs:

- The hash map is the standard one of each language.
- The keys are short. `std::string` in C++ and `str` in Blood keep such text inside, without a separate
  piece of memory.
- Products up to 10¹⁸ do not fit into a `number`, so Node counts the ways with `BigInt`.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 431 | 589 | 367 | 414 | 273 | 319 | 226 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 395. How it was
measured: see the [common README](../../../README.md).
