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

## Notes

What matters here is `toLowerCase`, going over a string by letters, `includes` and building a string
with `+=`. Go and Rust collect the answer in a buffer (`strings.Builder`, `String::push`), as is
usual in those languages.

## Time

| tz | Rust | Go | Node |
|---|---|---|---|
| 1080 | 397 | 876 | 1280 |

Milliseconds, lower is better. How it was measured: see the [common README](../README.md).
