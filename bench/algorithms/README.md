# Algorithms: tz, Rust, Go, Node

Ten Codeforces problems solved in four languages. Each folder has `main.tz`, `main.rs`, `main.go`,
`main.js` and a `README.md` with the problem, the solution and the time. A file holds only the solution
itself, one function, as on LeetCode: no `main` and no reading of input.

| Problem | Rating | Topic | Approach | tz | Rust | Go | Node |
|---|---|---|---|---|---|---|---|
| [string-task](string-task/README.md) | 1000 | Strings | single pass | 1080 | 397 | 876 | 1280 |
| [team-training](team-training/README.md) | 1300 | Greedy | closed formula | 458 | 409 | 464 | 588 |
| [bear-and-compressing](bear-and-compressing/README.md) | 1300 | Strings, dynamic programming | DP over the first letter | 415 | 850 | 800 | 402 |
| [taxes](taxes/README.md) | 1600 | Number theory | Goldbach + trial division | 426 | 402 | 530 | 491 |
| [nephren-gives-a-riddle](nephren-gives-a-riddle/README.md) | 1700 | Finding a place in a huge string | descent by lengths | 623 | 396 | 539 | 3181 |
| [string-coloring](string-coloring/README.md) | 1800 | Greedy | greedy, two sequences | 2291 | 434 | 413 | 1746 |
| [polandball-and-polygon](polandball-and-polygon/README.md) | 2000 | Data structures | Fenwick tree | 2543 | 2924 | 2381 | 4480 |
| [greg-and-friends](greg-and-friends/README.md) | 2100 | Graphs | BFS + binomials | 500 | 892 | 393 | 421 |
| [gukiz-and-binary-operations](gukiz-and-binary-operations/README.md) | 2100 | Combinatorics, matrices | matrix power, bit by bit | 485 | 643 | 411 | 1178 |
| [guess-the-tree](guess-the-tree/README.md) | 2300 | Trees, exhaustive search | backtracking | 633 | 402 | 487 | 976 |

Milliseconds, lower is better. Geometric mean relative to tz: Rust 0.82, Go 0.83, Node 1.43.

## Is the comparison fair

The approach, the steps and the data structures of a problem are the same in all four languages. Its
README names them and lists what differs. These differences come from the languages themselves:

- **Building a string.** `+=` in tz and Node, a buffer in Go and Rust, as is usual there: `string-task`,
  `string-coloring`, `nephren-gives-a-riddle`.
- **Letters.** Going over a string gives one-letter strings in tz and Node, and numbers in Go and Rust. In
  `string-coloring` comparing letters as strings takes more than half of the time of tz.
- **Large numbers.** tz, Go and Rust have 64-bit integers. A `number` in Node is exact only up to 2⁵³, so
  `nephren-gives-a-riddle`, `greg-and-friends` and `gukiz-and-binary-operations` use `BigInt`.
- **Hash maps.** Each language uses its standard one: `Map`, `map`, `HashMap`. The keys are the same.

## How it was measured

- The time was taken on earlier versions of these solutions, complete programs with the same approach.
  Some details of the code differ. Each program solved all the official tests of its problem many
  times in a row. The time was measured inside the program, without its start and the reading of input.
- The table shows the median of five runs, December 30, 2026. In places the runs differ by 20–50%, so a
  difference under 20% counts as a tie.
- The solutions in these folders were checked on all 497 official tests, and every answer is right.
- tz stage1238 with `-O`, rustc 1.99.1 with `opt-level=3`, go 1.23.4, node 24.13.1. Ryzen 9 9950X3D,
  Windows 11.

The problems are retold here; the full text is behind the link in the README of each problem.
