# String Task

[Codeforces 118/A](https://codeforces.com/problemset/problem/118/A), rating 1000. Strings.

## Problem

A word of Latin letters is given. Remove the vowels (`a o y e u i`), put a dot before each consonant
and make capital letters small.

Input:

```
aBAcAba
```

Output:

```
.b.c.b
```

## Solution

Go over the letters and collect the answer in a new string.

## Approach

- **Technique:** a single pass over the letters.
- **Complexity:** O(n).
- **Data:** the vowels are a string searched with `includes` / `contains`.

The steps and the data are the same in all the languages. What differs:

- The answer is built with `+=` in tz and Node, in a buffer in Go (`strings.Builder`), Rust and
  Rattle (`String::push`), C++ (`std::string`) and Blood (`push_char`).
- C++ has no function that makes a whole string lowercase, so it calls `std::tolower` for each letter.

## Time

| tz | Rust | Go | Node | C++ | Blood | Rattle (Linux) |
|---|---|---|---|---|---|---|
| 1080 | 397 | 876 | 1280 | 741 | 419 | 405 |

Milliseconds, lower is better. Rattle ran on Linux, where the same program in Rust took 258. How it was
measured: see the [common README](../../README.md).
