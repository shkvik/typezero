# Algorithms

1136 Codeforces problems solved in tz, Rust, Go, Node, C++, Blood and Rattle. The solutions are checked on
the official tests, and their time and memory are compared.

- [Time and memory](#time-and-memory): the 55 problems that take long enough to compare the languages.
- [Ten problems in detail](#ten-problems-in-detail): only the solution, as on LeetCode, with a description.
- [All problems](#all-problems): the list by topic with the time and memory of each problem, and how to check and
  measure them.

Two of the languages are new and still early previews:

- [Blood](https://github.com/anomalyco/blood) 0.0.28, a systems language.
- [Rattle](https://github.com/anthropics/rattle), a language close to Rust that can also prove a program
  correct. The solutions use its Rust dialect, so `main.rt` is `main.rs` with one more line, and they were
  built without proofs. It runs only on Linux.

## Time and memory

Each problem was run on its longest test. Geometric mean relative to tz, lower is better, by how long the
problem takes in the middle language:

|  | Problems | tz | Rust | Go | Node | C++ | Blood |
|---|---|---|---|---|---|---|---|
| Time, from 100 ms | 53 | 1 | 0.72 | 0.87 | 3.50 | 0.81 | 0.81 |
| Memory, from 100 ms | 53 | 1 | 0.91 | 1.94 | 9.31 | 0.93 | 0.94 |
| Time, 10 to 100 ms | 144 | 1 | 0.85 | 1.03 | 5.51 | 0.91 | 0.86 |
| Memory, 10 to 100 ms | 144 | 1 | 0.93 | 1.49 | 8.90 | 0.90 | 0.94 |

How often tz is faster or slower in the 53 problems from 100 ms. A difference under 10% counts as a tie:

| tz against | tz is faster | tie | tz is slower | of them more than twice |
|---|---|---|---|---|
| Rust | 6 | 17 | 30 | 12 |
| Go | 17 | 10 | 26 | 7 |
| Node | 52 | 1 | 0 | 0 |
| C++ | 10 | 10 | 33 | 8 |
| Blood | 7 | 18 | 28 | 7 |

Rattle was measured in WSL on the same machine, next to Rust. In the problems from 100 ms its time is 1.11
of Rust: it is faster in 10 of them, slower in 27, and 16 are ties. From 10 to 100 ms it is 0.96.

Two more problems from 100 ms are in the table below but not in the means, because their solutions differ in
the method and not only in the language. They are marked with ².

The other 937 problems take under 10 ms, and what they show is mostly the start of the program. The median
there:

|  | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|
| Time, ms | 3.4 | 3.6 | 4.4 | 28.5 | 3.4 | 3.6 | 0.8 | 0.6 |
| Memory, MB | 4.1 | 4.2 | 5.4 | 54.8 | 3.9 | 4.2 | 2.1 | 0.4 |

### The 55 problems

Each cell is the time in milliseconds and the most memory the program held at once in megabytes: `145 / 23`
is 145 ms and 23 MB. Lower is better. The problems where tz is the farthest behind the fastest language on
Windows come first.

| Problem | tz | Rust | Go | Node | C++ | Blood | Rust, Linux¹ | Rattle, Linux¹ |
|---|---|---|---|---|---|---|---|---|
| [free-market](dynamic-programming/plain/free-market) ² | 145 / 23 | 12 / 8.3 | 252 / 34 | 164 / 82 | 243 / 24 | 12 / 4.3 | 6 / 5.7 | 6 / 5.7 |
| [mark-and-spaceship](dynamic-programming/masks-and-matrices/mark-and-spaceship) | 4620 / 29 | 574 / 32 | 1034 / 84 | 5732 / 267 | 1426 / 62 | 907 / 23 | 430 / 31 | 290 / 28 |
| [multiset-of-strings](graphs/trees-and-search/multiset-of-strings) | 1744 / 28 | 337 / 22 | 377 / 45 | 2394 / 194 | 639 / 24 | 1684 / 22 | 331 / 20 | 887 / 21 |
| [graph-coloring-hard-version](graphs/graphs/graph-coloring-hard-version) | 502 / 15 | 104 / 12 | 121 / 19 | 707 / 91 | 197 / 11 | 509 / 10 | 96 / 10 | 262 / 11 |
| [bandit-blues](combinatorics/polynomials-and-probability/bandit-blues) | 509 / 17 | 128 / 14 | 146 / 25 | 846 / 83 | 233 / 15 | 512 / 14 | 114 / 15 | 262 / 13 |
| [string-counting](combinatorics/polynomials-and-probability/string-counting) | 1054 / 11 | 466 / 9.7 | 288 / 100 | 2264 / 311 | 463 / 9.4 | 401 / 9.4 | 175 / 8.2 | 201 / 6.3 |
| [three-minimums](combinatorics/polynomials-and-probability/three-minimums) | 1551 / 203 | 428 / 196 | 496 / 307 | 3469 / 417 | 701 / 198 | 1482 / 195 | 436 / 198 | 873 / 202 |
| [contact](geometry/contact) | 113 / 4.1 | 76 / 4.3 | 97 / 12 | 226 / 78 | 127 / 4.0 | 32 / 4.3 | 50 / 2.3 | 23 / 0.4 |
| [ehab-and-the-expected-gcd-problem](combinatorics/with-dp/ehab-and-the-expected-gcd-problem) | 220 / 4.1 | 65 / 4.2 | 143 / 5.4 | 1236 / 57 | 118 / 3.9 | 66 / 4.3 | 73 / 2.1 | 88 / 0.4 |
| [two-sorts](graphs/trees-and-search/two-sorts) | 439 / 27 | 131 / 11 | 256 / 37 | 4883 / 388 | 235 / 15 | 226 / 20 | 140 / 9.8 | 184 / 8.3 |
| [star-mst](graphs/graphs/star-mst) | 210 / 4.9 | 77 / 4.7 | 121 / 56 | 968 / 86 | 175 / 4.9 | 131 / 4.8 | 78 / 2.7 | 84 / 1.0 |
| [the-unbearable-lightness-of-weights](dynamic-programming/plain/the-unbearable-lightness-of-weights) | 168 / 11 | 113 / 7.6 | 127 / 15 | 363 / 64 | 104 / 11 | 62 / 11 | 137 / 5.8 | 122 / 4.1 |
| [bracket-insertion](graphs/trees-and-search/bracket-insertion) | 355 / 8.0 | 157 / 7.9 | 191 / 11 | 1510 / 66 | 133 / 7.6 | 153 / 8.2 | 162 / 6.1 | 213 / 9.8 |
| [sereja-and-sets](dynamic-programming/plain/sereja-and-sets) | 356 / 6.9 | 148 / 6.7 | 152 / 12 | 1389 / 68 | 151 / 8.3 | 148 / 6.8 | 150 / 3.9 | 150 / 2.5 |
| [wall-bars](dynamic-programming/plain/wall-bars) | 89 / 5.1 | 39 / 4.6 | 130 / 11 | 576 / 163 | 56 / 4.6 | 145 / 4.9 | 38 / 2.9 | 53 / 1.2 |
| [abnormal-permutation-pairs-hard-version](combinatorics/polynomials-and-probability/abnormal-permutation-pairs-hard-version) | 623 / 9.4 | 343 / 9.4 | 351 / 20 | 777 / 207 | 549 / 9.1 | 507 / 9.4 | 256 / 7.7 | 342 / 6.0 |
| [a-perfect-problem](combinatorics/with-dp/a-perfect-problem) | 217 / 4.7 | 123 / 4.7 | 138 / 11 | 1206 / 76 | 124 / 4.1 | 149 / 4.8 | 119 / 2.4 | 169 / 3.1 |
| [new-year-and-binary-tree-paths](graphs/trees-and-search/new-year-and-binary-tree-paths) | 165 / 4.1 | 154 / 4.4 | 213 / 46 | 557 / 59 | 186 / 4.0 | 96 / 4.2 | 137 / 2.3 | 126 / 0.4 |
| [geometrical-progression](number-theory/divisors-and-remainders/geometrical-progression) | 102 / 4.2 | 107 / 4.2 | 121 / 5.5 | 139 / 57 | 63 / 3.9 | 105 / 4.2 | 105 / 2.2 | 112 / 0.3 |
| [felicitys-big-secret-revealed](dynamic-programming/masks-and-matrices/felicitys-big-secret-revealed) | 207 / 60 | 135 / 60 | 159 / 63 | 368 / 115 | 145 / 59 | 131 / 60 | 128 / 58 | 146 / 56 |
| [paths](searching/paths) | 154 / 324 | 147 / 340 | 138 / 311 | 297 / 525 | 100 / 289 | 122 / 222 | 91 / 254 | 114 / 252 |
| [memory-and-scores](combinatorics/with-dp/memory-and-scores) | 199 / 9.9 | 132 / 9.8 | 132 / 22 | 330 / 158 | 206 / 9.5 | 182 / 9.8 | 109 / 8.1 | 103 / 6.4 |
| [chips-on-a-line](combinatorics/with-dp/chips-on-a-line) | 323 / 9.2 | 224 / 7.9 | 269 / 11 | 476 / 64 | 228 / 8.0 | 319 / 8.0 | 225 / 6.1 | 260 / 4.5 |
| [vasily-the-bear-and-painting-square](combinatorics/with-dp/vasily-the-bear-and-painting-square) | 183 / 4.2 | 140 / 4.2 | 174 / 11 | 641 / 59 | 127 / 3.9 | 155 / 4.4 | 149 / 2.2 | 179 / 0.4 |
| [axis-walking](combinatorics/with-dp/axis-walking) | 160 / 132 | 113 / 132 | 154 / 135 | 305 / 183 | 145 / 133 | 113 / 132 | 100 / 130 | 125 / 128 |
| [nezzar-and-chocolate-bars](combinatorics/polynomials-and-probability/nezzar-and-chocolate-bars) | 141 / 5.8 | 104 / 5.7 | 124 / 11 | 1713 / 149 | 100 / 5.2 | 116 / 6.1 | 102 / 3.5 | 134 / 2.4 |
| [max-correct-set](dynamic-programming/masks-and-matrices/max-correct-set) | 168 / 68 | 171 / 36 | 123 / 71 | 276 / 120 | 138 / 67 | 285 / 68 | 95 / 34 | 82 / 33 |
| [up-the-strip](dynamic-programming/plain/up-the-strip) | 103 / 34 | 99 / 34 | 101 / 37 | 251 / 117 | 76 / 34 | 80 / 34 | 146 / 32 | 198 / 31 |
| [liars-and-serge](dynamic-programming/plain/liars-and-serge) | 1049 / 5.8 | 808 / 5.3 | 984 / 11 | 7488 / 86 | 785 / 5.5 | 892 / 6.4 | 926 / 3.5 | 1048 / 2.7 |
| [the-sum-of-the-k-th-powers](math/formulas/the-sum-of-the-k-th-powers) | 128 / 49 | 113 / 43 | 113 / 59 | 1112 / 162 | 104 / 42 | 96 / 27 | 138 / 40 | 108 / 40 |
| [maxim-and-calculator](dynamic-programming/plain/maxim-and-calculator) | 695 / 72 | 527 / 57 | 595 / 123 | 1629 / 383 | 616 / 61 | 566 / 57 | 521 / 64 | 491 / 93 |
| [jellyfish-and-hack](dynamic-programming/plain/jellyfish-and-hack) | 1872 / 4.8 | 1448 / 4.7 | 1568 / 11 | 3057 / 66 | 1488 / 4.3 | 1522 / 4.3 | 1549 / 2.3 | 2267 / 0.9 |
| [jee-you-see](combinatorics/with-dp/jee-you-see) | 200 / 4.2 | 215 / 4.2 | 163 / 7.5 | 2477 / 59 | 156 / 3.9 | 167 / 4.3 | 234 / 2.2 | 226 / 0.4 |
| [battle-lemmings](dynamic-programming/plain/battle-lemmings) | 161 / 7.6 | 241 / 7.6 | 220 / 17 | 509 / 119 | 177 / 7.4 | 127 / 7.7 | 142 / 5.9 | 144 / 6.3 |
| [weak-subsequence](combinatorics/counting/weak-subsequence) | 187 / 26 | 184 / 19 | 218 / 38 | 1813 / 90 | 151 / 19 | 182 / 19 | 223 / 18 | 237 / 17 |
| [openstreetmap](searching/openstreetmap) | 148 / 72 | 135 / 72 | 143 / 75 | 6722 / 293 | 159 / 72 | 122 / 72 | 151 / 70 | 169 / 69 |
| [harry-the-potter](dynamic-programming/masks-and-matrices/harry-the-potter) | 177 / 14 | 151 / 5.8 | 147 / 16 | 376 / 73 | 157 / 13 | 168 / 13 | 169 / 3.1 | 174 / 1.3 |
| [riding-in-a-lift](combinatorics/with-dp/riding-in-a-lift) | 115 / 4.3 | 140 / 4.2 | 129 / 42 | 229 / 71 | 96 / 3.9 | 144 / 4.4 | 103 / 2.3 | 88 / 0.5 |
| [sports-betting](graphs/graphs/sports-betting) | 137 / 6.1 | 117 / 5.6 | 142 / 7.3 | 659 / 60 | 117 / 5.3 | 137 / 5.6 | 141 / 3.8 | 115 / 2.2 |
| [marek-and-matching-hard-version](combinatorics/polynomials-and-probability/marek-and-matching-hard-version) | 92 / 7.2 | 121 / 6.5 | 185 / 13 | 680 / 69 | 127 / 7.4 | 80 / 7.7 | 108 / 4.3 | 71 / 2.4 |
| [number-challenge](combinatorics/with-dp/number-challenge) | 105 / 4.1 | 93 / 4.2 | 195 / 5.5 | 319 / 58 | 141 / 3.9 | 170 / 4.2 | 94 / 2.2 | 105 / 0.3 |
| [bears-and-juice](dynamic-programming/plain/bears-and-juice) | 172 / 4.1 | 152 / 4.2 | 157 / 5.6 | 200 / 57 | 157 / 3.9 | 180 / 4.2 | 152 / 2.1 | 170 / 2.5 |
| [infinite-game](games-and-constructive/infinite-game) | 137 / 4.9 | 128 / 4.7 | 226 / 21 | 2747 / 209 | 293 / 4.2 | 124 / 4.6 | 118 / 2.8 | 114 / 1.1 |
| [card-guessing](combinatorics/polynomials-and-probability/card-guessing) | 162 / 4.2 | 148 / 4.2 | 170 / 11 | 2255 / 59 | 161 / 3.9 | 147 / 4.2 | 146 / 2.3 | 177 / 2.7 |
| [sky-full-of-stars](combinatorics/counting/sky-full-of-stars) | 144 / 26 | 141 / 19 | 179 / 42 | 1743 / 91 | 139 / 19 | 133 / 19 | 186 / 17 | 169 / 17 |
| [transforming-sequence](combinatorics/polynomials-and-probability/transforming-sequence) | 721 / 8.5 | 672 / 7.6 | 709 / 14 | 1491 / 93 | 677 / 7.0 | 692 / 7.0 | 649 / 5.9 | 636 / 5.0 |
| [four-divisors](searching/four-divisors) | 102 / 10 | 97 / 9.0 | 186 / 12 | 154 / 81 | 170 / 8.8 | 97 / 11 | 97 / 7.1 | 93 / 5.7 |
| [card-game-2025-e](combinatorics/polynomials-and-probability/card-game-2025-e) | 132 / 4.1 | 130 / 4.2 | 144 / 10 | 799 / 57 | 131 / 3.9 | 128 / 4.2 | 123 / 2.2 | 132 / 0.3 |
| [table](combinatorics/with-dp/table) | 113 / 4.3 | 111 / 4.2 | 127 / 10 | 1042 / 63 | 113 / 3.9 | 110 / 4.2 | 113 / 2.3 | 120 / 0.5 |
| [strange-function](dynamic-programming/plain/strange-function) | 144 / 4.1 | 739 / 4.8 | 778 / 47 | 343 / 63 | 532 / 4.4 | 142 / 4.2 | 454 / 2.3 | 213 / 2.5 |
| [permutation-sum](combinatorics/with-dp/permutation-sum) | 1277 / 4.1 | 1664 / 4.2 | 2479 / 5.5 | 2322 / 55 | 1634 / 3.9 | 1530 / 4.2 | 1700 / 2.2 | 2083 / 0.3 |
| [formalism-for-formalism](dynamic-programming/masks-and-matrices/formalism-for-formalism) ² | 38 / 4.1 | 530 / 4.3 | 639 / 15 | 405 / 71 | 692 / 4.0 | 651 / 4.3 | 702 / 2.1 | 759 / 0.3 |
| [zero-xor-array](dynamic-programming/masks-and-matrices/zero-xor-array) | 168 / 4.1 | 172 / 4.2 | 275 / 11 | 2028 / 63 | 178 / 3.9 | 225 / 4.3 | 164 / 2.1 | 256 / 0.3 |
| [red-green-towers](dynamic-programming/plain/red-green-towers) | 79 / 5.7 | 123 / 5.2 | 136 / 7.0 | 338 / 56 | 111 / 4.9 | 117 / 5.2 | 146 / 3.5 | 127 / 1.8 |
| [tennis-rackets](geometry/tennis-rackets) | 228 / 4.1 | 228 / 4.2 | 269 / 5.5 | 234 / 57 | 228 / 3.9 | 231 / 4.2 | 234 / 2.2 | 298 / 0.3 |

¹ Do not compare the Linux columns with the others directly: the same Rust programs took from 0.4 to
1.5 of their Windows time there.

² `free-market`: Rust, Rattle and Blood mark the sums in an array, the others keep them in a set.
`formalism-for-formalism`: only tz and Node skip the states that have no ways.

### What to keep in mind

- **The algorithm is the same, the code is not.** Each solution is written the way its language is usually
  written, and the details were not compared line by line. For example, `mark-and-spaceship` keeps points in
  arrays of a fixed length in Rust, Go and C++, and packs them into one number in tz, Node and Blood.
- **Under 100 ms** nobody looked for solutions that do different work, and there are such. In `game-23` tz
  tries both moves every time, while Rust and C++ stop at the first that fits.
- **Power series.** `multiset-of-strings`, `graph-coloring-hard-version`, `bandit-blues` and `three-minimums`
  use the number theoretic transform, and tz is three to five times slower than Rust and Go there. Blood is
  as slow as tz. Both read the lists by index in the inner loop, while Rust and Go cut them into parts
  first. Whether this is the reason has not been checked.
- **Large numbers in Node.** A `number` is exact only up to 2⁵³. Many solutions multiply in two steps because
  of that, and 6 of the 55 use `BigInt`:
  `marek-and-matching-hard-version`, `jee-you-see`, `table`, `zero-xor-array`, `two-sorts` and `openstreetmap`.
  `openstreetmap` uses it even for indexes, so its time says little about Node. Without it the mean of Node
  is 3.33.
- **Processor.** Blood builds for processors with AVX2 by default. tz, Rust, Go and C++ build for any x86-64.

### How it was measured

- All the programs ran on all the tests first. For each problem the test that is the longest in the middle
  language was taken. The table above holds the problems where it takes at least 100 ms in the middle language.
- The programs ran one at a time, five times each, in turns, and the tables show the median. Among the 55
  problems half of the programs differ by no more than 3% between the runs, and nine of ten by no more than 8%.
- The time is that of the whole program, with its start and the reading of input. The memory is from the
  same runs, so a test with less work but more memory is not seen.
- tz stage1238 with `-O`, rustc 1.99.1 with `opt-level=3`, go 1.23.4, node 24.13.1, clang++ 23.1.3 with
  `-O2`, blood 0.0.28 with its defaults, Rattle built from its commit `3237c149` with `-O3`.
  Ryzen 9 9950X3D, Windows 11, one half of the cores; Ubuntu 24.04 in WSL. December 31, 2026.

## Ten problems in detail

Each of the ten folders has a `README.md` with the problem, the solution and the time. A file holds only the
solution itself, as on LeetCode: no `main` and no reading of input.

The times in this section are from another measurement: each program solved all its tests many times in a
row, and its start was not counted. The time and memory of one run, as for all the other problems, are in
the lists by topic. For that the functions got a few lines that read the input and print the answer; these
programs are not kept here.

| Problem | Rating | Topic | Approach | tz | Rust | Go | Node | C++ | Blood | Rattle¹ |
|---|---|---|---|---|---|---|---|---|---|---|
| [string-task](strings/string-task/README.md) | 1000 | Strings | single pass | 1080 | 397 | 876 | 1280 | 741 | 419 | 405 |
| [team-training](greedy/choice/team-training/README.md) | 1300 | Greedy | closed formula | 458 | 409 | 464 | 588 | 466 | 450 | 742 |
| [bear-and-compressing](strings/bear-and-compressing/README.md) | 1300 | Strings, dynamic programming | DP over the first letter | 415 | 850 | 800 | 402 | 445 | 474 | 295 |
| [taxes](number-theory/primes/taxes/README.md) | 1600 | Number theory | Goldbach + trial division | 426 | 402 | 530 | 491 | 446 | 442 | 509 |
| [nephren-gives-a-riddle](strings/nephren-gives-a-riddle/README.md) | 1700 | Finding a place in a huge string | descent by lengths | 623 | 396 | 539 | 3181 | 391 | 375 | 364 |
| [string-coloring](greedy/choice/string-coloring/README.md) | 1800 | Greedy | greedy, two sequences | 2291 | 434 | 413 | 1746 | 355 | 423 | 152 |
| [polandball-and-polygon](searching/polandball-and-polygon/README.md) | 2000 | Data structures | Fenwick tree | 2543 | 2924 | 2381 | 4480 | 2990 | 2624 | 2255 |
| [greg-and-friends](graphs/trees-and-search/greg-and-friends/README.md) | 2100 | Graphs | BFS + binomials | 431 | 589 | 367 | 414 | 273 | 319 | 226 |
| [gukiz-and-binary-operations](combinatorics/counting/gukiz-and-binary-operations/README.md) | 2100 | Combinatorics, matrices | matrix power, bit by bit | 485 | 643 | 411 | 1178 | 280 | 672 | 414 |
| [guess-the-tree](graphs/trees-and-search/guess-the-tree/README.md) | 2300 | Trees, exhaustive search | backtracking | 633 | 402 | 487 | 976 | 477 | 384 | 451 |

Milliseconds, lower is better. Geometric mean relative to tz: Rust 0.80, Go 0.83, Node 1.45,
C++ 0.69, Blood 0.71.

¹ Rattle runs only on Linux, so this column was measured in WSL on the same machine. Do not compare it with
the other columns directly: the Rust programs of this table took from 0.6 to 1.2 of their Windows time
there. The same text built by Rust and by Rattle, both on Linux:

| Problem | Rust | Rattle | Rattle / Rust |
|---|---|---|---|
| string-task | 258 | 405 | 1.57 |
| team-training | 527 | 742 | 1.41 |
| bear-and-compressing | 694 | 295 | 0.43 |
| taxes | 381 | 509 | 1.34 |
| nephren-gives-a-riddle | 312 | 364 | 1.17 |
| string-coloring | 292 | 152 | 0.52 |
| polandball-and-polygon | 2419 | 2255 | 0.93 |
| greg-and-friends | 395 | 226 | 0.57 |
| gukiz-and-binary-operations | 382 | 414 | 1.08 |
| guess-the-tree | 386 | 451 | 1.17 |

Geometric mean: Rattle 0.94 of Rust.

### Is the comparison fair

The approach, the steps and the data structures of a problem are the same in all the languages. Its
README names them and lists what differs. These differences come from the languages themselves:

- **Building a string.** `+=` in tz and Node, a buffer in the others, as is usual there: `string-task`,
  `string-coloring`, `nephren-gives-a-riddle`.
- **Letters.** Going over a string gives one-letter strings in tz and Node, and numbers in the others. In
  `string-coloring` comparing letters as strings takes more than half of the time of tz.
- **Large numbers.** All but Node have 64-bit integers. A `number` in Node is exact only up to 2⁵³, so
  `nephren-gives-a-riddle`, `greg-and-friends` and `gukiz-and-binary-operations` use `BigInt`.
- **Hash maps.** Each language uses its standard one. The keys are the same. The map of Rattle hashes with
  a fast function and a fixed seed, the one of Rust with SipHash and a random seed.
- **Checks.** Blood and Rattle stop the program when an integer overflows, and check every index. C++
  checks neither.

### How it was measured

- The time of tz, Rust, Go and Node was taken on earlier versions of these solutions, complete programs
  with the same approach. Some details of the code differ. C++ and Blood were measured later the same day
  on the solutions from these folders, with the same input and the same number of repeats. Rust ran next
  to them and was as fast as before. Rattle was measured the same evening in WSL (Ubuntu 24.04),
  also on the solutions from these folders, with Rust next to it.
- Each program solved all the official tests of its problem many times in a row. The time was measured
  inside the program, without its start and the reading of input.
- The first measurement of `greg-and-friends` was disturbed by other work on the machine, so this row was
  measured again in all the languages.
- The table shows the median of five runs, December 30, 2026. In places the runs differ by 20–50%, so a
  difference under 20% counts as a tie.
- The solutions in the ten folders were checked on all 497 official tests, and every answer is right.
- tz stage1238 with `-O`, rustc 1.99.1 with `opt-level=3`, go 1.23.4, node 24.13.1, clang++ 23.1.3 with
  `-O3`, blood 0.0.28 with its release build, Rattle built from its commit `3237c149` with `-O3`.
  Ryzen 9 9950X3D, Windows 11.

The problems are retold here; the full text is behind the link in the README of each problem.

## All problems

The problems are sorted by topic: `<topic>/<problem>`. The topics follow the tags of Codeforces. If a
problem has several tags, the narrowest one counts, and obvious misses of the tags are corrected by the
solution.

The folder of a problem holds the tests, `cases.json`, and a complete program in every language: `main.tz`,
`main.rs`, `main.go`, `main.js`, `main.cpp`, `main.blood` and `main.rt` for Rattle. In the ten folders above
these files hold only a function, and the complete program is `program.tz`.

What the solutions share, such as reading the input, powers modulo a number and power series, is in
`input.tz`, `lists.tz` and `series.tz` for tz and in the folder `shared` for the other languages.

### Check

```
python bench/algorithms/run.py [--lang tz,rust,go,node,cpp,blood,rattle] [--debug] [topic or problem ...]
```

It builds every program and runs it on its tests. `run.py graphs` checks one topic, `run.py taxes` one
problem. Without `--lang` only tz is checked. `--debug` builds tz without `-O` and checks the owners of
every value while the program runs.

The compiler of tz is `build/bin/tz.exe`, or the one in the variable `TZ_EXE`. The others are taken from
`PATH`, or from `CXX`, `BLOOD_EXE` and `RATTLE_HOME`, the folder with `build/rattle` and `library`.

Outside of the ten folders every language passes all 65 865 tests of its 1126 problems.

### Measure

```
python bench/algorithms/compare.py find [--lang ...] [topic or problem ...]
python bench/algorithms/compare.py measure [--lang ...] [--limit 100] [--find] [--new] [topic or problem ...]
```

`find` runs all the tests and notes their time, `measure` compares the languages on the longest test of each
problem. With `--find` it does both at once, with `--new` it leaves out the problems that have a result. The
numbers here come from `measure --find --limit 0`. The results are written to `build/codeforces`.

### Topics

The tests come from the dataset [open-r1/codeforces](https://huggingface.co/datasets/open-r1/codeforces),
license CC BY 4.0. Very large tests are left out. The lists below link to the solutions in tz; the other
languages are in the same folders.

The last columns are the time in milliseconds and the most memory held at once in megabytes, as in
[Time and memory](#time-and-memory): `4 / 4.1` is 4 ms and 4.1 MB. A run of 3–4 ms, or about 30 ms in Node, is
the start of the program and little else. The last two columns were measured on Linux.

| Topic | Problems | What is inside |
|---|---|---|
| [Math: formulas](#math-formulas) | 88 | a formula or a few lines of arithmetic |
| [Math: calculation](#math-calculation) | 80 | arithmetic step by step, by the rules of the problem |
| [Implementation: text](#implementation-text) | 62 | do what the problem says, with text |
| [Implementation: lists](#implementation-lists) | 49 | do what the problem says, with lists |
| [Implementation: numbers](#implementation-numbers) | 51 | do what the problem says, with numbers |
| [Combinatorics: counting](#combinatorics-counting) | 55 | counting by formulas |
| [Combinatorics: with DP](#combinatorics-with-dp) | 62 | counting by dynamic programming |
| [Combinatorics: polynomials and probability](#combinatorics-polynomials-and-probability) | 42 | products of polynomials, probabilities, expected values |
| [Greedy: choice](#greedy-choice) | 70 | the best choice at every step |
| [Greedy: sorting](#greedy-sorting) | 37 | sort first, then choose |
| [Dynamic programming: plain](#dynamic-programming-plain) | 54 | an answer from the answers to smaller parts |
| [Dynamic programming: masks and matrices](#dynamic-programming-masks-and-matrices) | 32 | states in the bits of a number, powers of matrices |
| [Number theory: divisors and remainders](#number-theory-divisors-and-remainders) | 71 | divisors, remainders, common divisors |
| [Number theory: primes](#number-theory-primes) | 33 | prime numbers and factors |
| [Graphs: graphs](#graphs-graphs) | 31 | cycles, components, shortest paths, flows |
| [Graphs: trees and search](#graphs-trees-and-search) | 33 | trees, depth-first and breadth-first search |
| [Brute force](#brute-force) | 81 | try every possibility |
| [Strings](#strings) | 67 | search, compare and change text |
| [Games and constructive](#games-and-constructive) | 47 | who wins; build an answer that fits |
| [Searching](#searching) | 54 | binary search, two pointers, data structures |
| [Geometry](#geometry) | 37 | points, figures, distances |

### Math: formulas

Folder `math/formulas`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Watermelon](math/formulas/watermelon/main.tz) | [4/A](https://codeforces.com/problemset/problem/4/A) | 800 | brute force, math | 20 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Triangular numbers](math/formulas/triangular-numbers/main.tz) | [47/A](https://codeforces.com/problemset/problem/47/A) | 800 | brute force, math | 71 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Domino piling](math/formulas/domino-piling/main.tz) | [50/A](https://codeforces.com/problemset/problem/50/A) | 800 | greedy, math | 35 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Elephant](math/formulas/elephant/main.tz) | [617/A](https://codeforces.com/problemset/problem/617/A) | 800 | math | 34 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Little Artem and Presents](math/formulas/little-artem-and-presents/main.tz) | [669/A](https://codeforces.com/problemset/problem/669/A) | 800 | math | 26 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Display Size](math/formulas/display-size/main.tz) | [747/A](https://codeforces.com/problemset/problem/747/A) | 800 | brute force, math | 43 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Key races](math/formulas/key-races/main.tz) | [835/A](https://codeforces.com/problemset/problem/835/A) | 800 | math | 32 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Quirky Quantifiers](math/formulas/quirky-quantifiers/main.tz) | [952/A](https://codeforces.com/problemset/problem/952/A) | 800 | math | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Splits](math/formulas/splits/main.tz) | [964/A](https://codeforces.com/problemset/problem/964/A) | 800 | math | 63 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Paper Airplanes](math/formulas/paper-airplanes/main.tz) | [965/A](https://codeforces.com/problemset/problem/965/A) | 800 | math | 18 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Piles With Stones](math/formulas/piles-with-stones/main.tz) | [1013/A](https://codeforces.com/problemset/problem/1013/A) | 800 | math | 91 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Petya and Origami](math/formulas/petya-and-origami/main.tz) | [1080/A](https://codeforces.com/problemset/problem/1080/A) | 800 | math | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Integer Sequence Dividing](math/formulas/integer-sequence-dividing/main.tz) | [1102/A](https://codeforces.com/problemset/problem/1102/A) | 800 | math | 54 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Sea Battle](math/formulas/sea-battle/main.tz) | [1131/A](https://codeforces.com/problemset/problem/1131/A) | 800 | math | 22 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Alex and a Rhombus](math/formulas/alex-and-a-rhombus/main.tz) | [1180/A](https://codeforces.com/problemset/problem/1180/A) | 800 | dp, implementation, math | 60 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Ropewalkers](math/formulas/ropewalkers/main.tz) | [1185/A](https://codeforces.com/problemset/problem/1185/A) | 800 | math | 49 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Accumulation of Dominoes](math/formulas/accumulation-of-dominoes/main.tz) | [1725/A](https://codeforces.com/problemset/problem/1725/A) | 800 | math | 18 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Узкая дорога](math/formulas/1769-a/main.tz) | [1769/A](https://codeforces.com/problemset/problem/1769/A) | 800 | *special, math | 26 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Toy Army](math/formulas/toy-army/main.tz) | [84/A](https://codeforces.com/problemset/problem/84/A) | 900 | math, number theory | 23 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Even Odds](math/formulas/even-odds/main.tz) | [318/A](https://codeforces.com/problemset/problem/318/A) | 900 | math | 25 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Trip For Meal](math/formulas/trip-for-meal/main.tz) | [876/A](https://codeforces.com/problemset/problem/876/A) | 900 | math | 48 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Kitchen Utensils](math/formulas/kitchen-utensils/main.tz) | [1032/A](https://codeforces.com/problemset/problem/1032/A) | 900 | - | 23 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Theatre Square](math/formulas/theatre-square/main.tz) | [1/A](https://codeforces.com/problemset/problem/1/A) | 1000 | math | 20 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Cifera](math/formulas/cifera/main.tz) | [114/A](https://codeforces.com/problemset/problem/114/A) | 1000 | math | 64 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [The number of positions](math/formulas/the-number-of-positions/main.tz) | [124/A](https://codeforces.com/problemset/problem/124/A) | 1000 | math | 50 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Help Vasilisa the Wise 2](math/formulas/help-vasilisa-the-wise-2/main.tz) | [143/A](https://codeforces.com/problemset/problem/143/A) | 1000 | brute force, math | 52 | 4 / 4.1 | 4 / 4.3 | 5 / 5.4 | 31 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Expression](math/formulas/expression/main.tz) | [479/A](https://codeforces.com/problemset/problem/479/A) | 1000 | brute force, math | 29 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Drazil and Date](math/formulas/drazil-and-date/main.tz) | [515/A](https://codeforces.com/problemset/problem/515/A) | 1000 | math | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Pizza, Pizza, Pizza!!!](math/formulas/pizza-pizza-pizza/main.tz) | [979/A](https://codeforces.com/problemset/problem/979/A) | 1000 | math | 47 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Pair of Toys](math/formulas/pair-of-toys/main.tz) | [1023/B](https://codeforces.com/problemset/problem/1023/B) | 1000 | math | 106 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Function Height](math/formulas/function-height/main.tz) | [1036/A](https://codeforces.com/problemset/problem/1036/A) | 1000 | math | 60 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Buying a TV Set](math/formulas/buying-a-tv-set/main.tz) | [1041/B](https://codeforces.com/problemset/problem/1041/B) | 1000 | math | 75 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Filling Shapes](math/formulas/filling-shapes/main.tz) | [1182/A](https://codeforces.com/problemset/problem/1182/A) | 1000 | dp, math | 22 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [BowWow and the Timetable](math/formulas/bowwow-and-the-timetable/main.tz) | [1204/A](https://codeforces.com/problemset/problem/1204/A) | 1000 | math | 50 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Rook, Bishop and King](math/formulas/rook-bishop-and-king/main.tz) | [370/A](https://codeforces.com/problemset/problem/370/A) | 1100 | graphs, math, shortest paths | 42 | 4 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [The Monster and the Squirrel](math/formulas/the-monster-and-the-squirrel/main.tz) | [592/B](https://codeforces.com/problemset/problem/592/B) | 1100 | math | 24 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Home Numbers](math/formulas/home-numbers/main.tz) | [638/A](https://codeforces.com/problemset/problem/638/A) | 1100 | *special, constructive algorithms, math | 69 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Infinite Sequence](math/formulas/infinite-sequence/main.tz) | [675/A](https://codeforces.com/problemset/problem/675/A) | 1100 | math | 178 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Eternal Immortality](math/formulas/the-eternal-immortality/main.tz) | [869/B](https://codeforces.com/problemset/problem/869/B) | 1100 | math | 63 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [High School: Become Human](math/formulas/high-school-become-human/main.tz) | [987/B](https://codeforces.com/problemset/problem/987/B) | 1100 | math | 48 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.7 | 1 / 0.4 |
| [Div Times Mod](math/formulas/div-times-mod/main.tz) | [1085/B](https://codeforces.com/problemset/problem/1085/B) | 1100 | math | 28 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Badges](math/formulas/badges/main.tz) | [1214/B](https://codeforces.com/problemset/problem/1214/B) | 1100 | brute force, math | 35 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Pythagorean Theorem II](math/formulas/pythagorean-theorem-ii/main.tz) | [304/A](https://codeforces.com/problemset/problem/304/A) | 1200 | brute force, math | 32 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Simple Molecules](math/formulas/simple-molecules/main.tz) | [344/B](https://codeforces.com/problemset/problem/344/B) | 1200 | brute force, graphs, math | 32 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Table Tennis Game 2](math/formulas/table-tennis-game-2/main.tz) | [765/C](https://codeforces.com/problemset/problem/765/C) | 1200 | math | 279 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Classroom Watch](math/formulas/classroom-watch/main.tz) | [875/A](https://codeforces.com/problemset/problem/875/A) | 1200 | brute force, math | 18 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Minimum Triangulation](math/formulas/minimum-triangulation/main.tz) | [1140/D](https://codeforces.com/problemset/problem/1140/D) | 1200 | dp, greedy, math | 55 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Make Them Equal](math/formulas/make-them-equal/main.tz) | [1154/B](https://codeforces.com/problemset/problem/1154/B) | 1200 | math | 155 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Cookies](math/formulas/cookies/main.tz) | [70/A](https://codeforces.com/problemset/problem/70/A) | 1300 | math | 25 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Plant](math/formulas/plant/main.tz) | [185/A](https://codeforces.com/problemset/problem/185/A) | 1300 | math | 49 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Counting Rhombi](math/formulas/counting-rhombi/main.tz) | [189/B](https://codeforces.com/problemset/problem/189/B) | 1300 | brute force, math | 26 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Okabe and Banana Trees](math/formulas/okabe-and-banana-trees/main.tz) | [821/B](https://codeforces.com/problemset/problem/821/B) | 1300 | brute force, math | 38 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Move and Turn](math/formulas/move-and-turn/main.tz) | [1459/B](https://codeforces.com/problemset/problem/1459/B) | 1300 | dp, math | 18 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Measuring Lengths in Baden](math/formulas/measuring-lengths-in-baden/main.tz) | [125/A](https://codeforces.com/problemset/problem/125/A) | 1400 | math | 22 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Flying Saucer Segments](math/formulas/flying-saucer-segments/main.tz) | [226/A](https://codeforces.com/problemset/problem/226/A) | 1400 | math | 78 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Birthday](math/formulas/birthday/main.tz) | [1068/A](https://codeforces.com/problemset/problem/1068/A) | 1400 | math | 91 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Optimal Currency Exchange](math/formulas/optimal-currency-exchange/main.tz) | [1214/A](https://codeforces.com/problemset/problem/1214/A) | 1400 | brute force, math | 47 | 4 / 4.1 | 5 / 4.2 | 5 / 5.4 | 32 / 55 | 4 / 3.9 | 5 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Sum](math/formulas/sum/main.tz) | [49/B](https://codeforces.com/problemset/problem/49/B) | 1500 | math | 67 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Jumping Jack](math/formulas/jumping-jack/main.tz) | [11/B](https://codeforces.com/problemset/problem/11/B) | 1600 | math | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Repaintings](math/formulas/repaintings/main.tz) | [40/B](https://codeforces.com/problemset/problem/40/B) | 1600 | math | 70 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Reflection](math/formulas/reflection/main.tz) | [86/A](https://codeforces.com/problemset/problem/86/A) | 1600 | math | 84 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Help Farmer](math/formulas/help-farmer/main.tz) | [142/A](https://codeforces.com/problemset/problem/142/A) | 1600 | brute force, math | 100 | 8 / 5.7 | 6 / 5.7 | 9 / 7.8 | 50 / 62 | 7 / 5.2 | 7 / 5.8 | 3 / 3.1 | 3 / 1.4 |
| [Dreamoon and Sums](math/formulas/dreamoon-and-sums/main.tz) | [476/C](https://codeforces.com/problemset/problem/476/C) | 1600 | math | 59 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Nastya and a Wardrobe](math/formulas/nastya-and-a-wardrobe/main.tz) | [992/C](https://codeforces.com/problemset/problem/992/C) | 1600 | math | 76 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [p-binary](math/formulas/p-binary/main.tz) | [1225/C](https://codeforces.com/problemset/problem/1225/C) | 1600 | bitmasks, brute force, math | 50 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Platforms](math/formulas/platforms/main.tz) | [18/B](https://codeforces.com/problemset/problem/18/B) | 1700 | brute force, math | 35 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 34 / 57 | 6 / 3.9 | 5 / 4.3 | 2 / 2.2 | 2 / 0.3 |
| [Flea](math/formulas/flea/main.tz) | [32/C](https://codeforces.com/problemset/problem/32/C) | 1700 | math | 34 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [The Beatles](math/formulas/the-beatles/main.tz) | [1142/A](https://codeforces.com/problemset/problem/1142/A) | 1700 | brute force, math | 37 | 36 / 13 | 25 / 4.2 | 31 / 5.4 | 158 / 82 | 13 / 3.9 | 24 / 4.2 | 21 / 2.1 | 21 / 0.4 |
| [Squares](math/formulas/squares/main.tz) | [123/B](https://codeforces.com/problemset/problem/123/B) | 1800 | math | 130 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Big Race](math/formulas/the-big-race/main.tz) | [592/C](https://codeforces.com/problemset/problem/592/C) | 1800 | math | 114 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Golden Age](math/formulas/the-golden-age/main.tz) | [813/B](https://codeforces.com/problemset/problem/813/B) | 1800 | brute force, math | 85 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Shovel Sale](math/formulas/shovel-sale/main.tz) | [899/D](https://codeforces.com/problemset/problem/899/D) | 1800 | constructive algorithms, math | 106 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Spongebob and Squares](math/formulas/spongebob-and-squares/main.tz) | [599/D](https://codeforces.com/problemset/problem/599/D) | 1900 | brute force, math | 80 | 5 / 4.1 | 6 / 4.2 | 6 / 5.4 | 54 / 57 | 5 / 3.9 | 6 / 4.3 | 3 / 2.2 | 3 / 0.4 |
| [A rectangle](math/formulas/a-rectangle/main.tz) | [630/E](https://codeforces.com/problemset/problem/630/E) | 1900 | math | 42 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Road to Post Office](math/formulas/road-to-post-office/main.tz) | [702/D](https://codeforces.com/problemset/problem/702/D) | 1900 | math | 129 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Wonder Room](math/formulas/wonder-room/main.tz) | [466/B](https://codeforces.com/problemset/problem/466/B) | 2000 | brute force, math | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 56 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [A Determined Cleanup](math/formulas/a-determined-cleanup/main.tz) | [933/B](https://codeforces.com/problemset/problem/933/B) | 2000 | math | 40 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Greedy Arkady](math/formulas/greedy-arkady/main.tz) | [965/C](https://codeforces.com/problemset/problem/965/C) | 2000 | math | 25 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Little C Loves 3 II](math/formulas/little-c-loves-3-ii/main.tz) | [1034/B](https://codeforces.com/problemset/problem/1034/B) | 2200 | brute force, constructive algorithms, flows, graph matchings | 52 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Square Equation Roots](math/formulas/square-equation-roots/main.tz) | [50/E](https://codeforces.com/problemset/problem/50/E) | 2300 | math | 50 | 32 / 80 | 31 / 42 | 33 / 83 | 129 / 135 | 28 / 80 | 145 / 80 | 29 / 2.1 | 19 / 0.3 |
| [Rat Kwesh and Cheese](math/formulas/rat-kwesh-and-cheese/main.tz) | [621/D](https://codeforces.com/problemset/problem/621/D) | 2400 | brute force, constructive algorithms, math | 152 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.7 | 1 / 0.3 |
| [Olympic Games](math/formulas/olympic-games/main.tz) | [401/E](https://codeforces.com/problemset/problem/401/E) | 2500 | math | 60 | 12 / 4.9 | 15 / 4.7 | 14 / 11 | 67 / 61 | 19 / 4.4 | 9 / 4.5 | 10 / 2.7 | 7 / 1.0 |
| [The Sum of the k-th Powers](math/formulas/the-sum-of-the-k-th-powers/main.tz) | [622/F](https://codeforces.com/problemset/problem/622/F) | 2600 | math | 21 | 128 / 49 | 113 / 43 | 113 / 59 | 1112 / 162 | 104 / 42 | 96 / 27 | 138 / 40 | 108 / 40 |
| [Candies for Children](math/formulas/candies-for-children/main.tz) | [1063/D](https://codeforces.com/problemset/problem/1063/D) | 2600 | brute force, math | 54 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lucky Interval](math/formulas/lucky-interval/main.tz) | [109/E](https://codeforces.com/problemset/problem/109/E) | 2700 | brute force, math | 166 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 28 / 56 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Vasya and Polynomial](math/formulas/vasya-and-polynomial/main.tz) | [493/E](https://codeforces.com/problemset/problem/493/E) | 2800 | math | 40 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Security System](math/formulas/security-system/main.tz) | [79/E](https://codeforces.com/problemset/problem/79/E) | 2900 | math | 39 | 5 / 4.7 | 4 / 4.2 | 5 / 5.6 | 40 / 60 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Circles of Waiting](math/formulas/circles-of-waiting/main.tz) | [963/E](https://codeforces.com/problemset/problem/963/E) | 3100 | math | 123 | 85 / 17 | 73 / 17 | 82 / 21 | 885 / 89 | 61 / 17 | 82 / 21 | 77 / 15 | 72 / 16 |

### Math: calculation

Folder `math/calculation`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Chips](math/calculation/chips/main.tz) | [92/A](https://codeforces.com/problemset/problem/92/A) | 800 | implementation, math | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Soft Drinking](math/calculation/soft-drinking/main.tz) | [151/A](https://codeforces.com/problemset/problem/151/A) | 800 | implementation, math | 27 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Perfect Permutation](math/calculation/perfect-permutation/main.tz) | [233/A](https://codeforces.com/problemset/problem/233/A) | 800 | implementation, math | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Calculating Function](math/calculation/calculating-function/main.tz) | [486/A](https://codeforces.com/problemset/problem/486/A) | 800 | implementation, math | 39 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Soldier and Bananas](math/calculation/soldier-and-bananas/main.tz) | [546/A](https://codeforces.com/problemset/problem/546/A) | 800 | brute force, implementation, math | 15 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vasya the Hipster](math/calculation/vasya-the-hipster/main.tz) | [581/A](https://codeforces.com/problemset/problem/581/A) | 800 | implementation, math | 30 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Professor GukiZ's Robot](math/calculation/professor-gukizs-robot/main.tz) | [620/A](https://codeforces.com/problemset/problem/620/A) | 800 | implementation, math | 75 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Johny Likes Numbers](math/calculation/johny-likes-numbers/main.tz) | [678/A](https://codeforces.com/problemset/problem/678/A) | 800 | implementation, math | 37 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Compote](math/calculation/compote/main.tz) | [746/A](https://codeforces.com/problemset/problem/746/A) | 800 | implementation, math | 84 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Santa Claus and a Place in a Class](math/calculation/santa-claus-and-a-place-in-a-class/main.tz) | [748/A](https://codeforces.com/problemset/problem/748/A) | 800 | implementation, math | 46 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Petr and a calendar](math/calculation/petr-and-a-calendar/main.tz) | [760/A](https://codeforces.com/problemset/problem/760/A) | 800 | implementation, math | 104 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Diplomas and Certificates](math/calculation/diplomas-and-certificates/main.tz) | [818/A](https://codeforces.com/problemset/problem/818/A) | 800 | implementation, math | 44 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Arpa and a research in Mexican wave](math/calculation/arpa-and-a-research-in-mexican-wave/main.tz) | [851/A](https://codeforces.com/problemset/problem/851/A) | 800 | implementation, math | 166 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Left-handers, Right-handers and Ambidexters](math/calculation/left-handers-right-handers-and-ambidexters/main.tz) | [950/A](https://codeforces.com/problemset/problem/950/A) | 800 | implementation, math | 79 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Golden Plate](math/calculation/golden-plate/main.tz) | [1031/A](https://codeforces.com/problemset/problem/1031/A) | 800 | implementation, math | 26 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Elections](math/calculation/elections/main.tz) | [1043/A](https://codeforces.com/problemset/problem/1043/A) | 800 | implementation, math | 47 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [The King's Race](math/calculation/the-kings-race/main.tz) | [1075/A](https://codeforces.com/problemset/problem/1075/A) | 800 | implementation, math | 38 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [New Year and the Christmas Ornament](math/calculation/new-year-and-the-christmas-ornament/main.tz) | [1091/A](https://codeforces.com/problemset/problem/1091/A) | 800 | brute force, implementation, math | 42 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [A pile of stones](math/calculation/a-pile-of-stones/main.tz) | [1159/A](https://codeforces.com/problemset/problem/1159/A) | 800 | implementation, math | 82 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Wizards and Demonstration](math/calculation/wizards-and-demonstration/main.tz) | [168/A](https://codeforces.com/problemset/problem/168/A) | 900 | implementation, math | 43 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Exams](math/calculation/exams/main.tz) | [194/A](https://codeforces.com/problemset/problem/194/A) | 900 | implementation, math | 38 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vasya and Socks](math/calculation/vasya-and-socks/main.tz) | [460/A](https://codeforces.com/problemset/problem/460/A) | 900 | brute force, implementation, math | 26 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Minimum Difficulty](math/calculation/minimum-difficulty/main.tz) | [496/A](https://codeforces.com/problemset/problem/496/A) | 900 | brute force, implementation, math | 19 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Pineapple Incident](math/calculation/pineapple-incident/main.tz) | [697/A](https://codeforces.com/problemset/problem/697/A) | 900 | implementation, math | 95 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Straight «A»](math/calculation/straight-a/main.tz) | [810/A](https://codeforces.com/problemset/problem/810/A) | 900 | implementation, math | 106 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Modular Exponentiation](math/calculation/modular-exponentiation/main.tz) | [913/A](https://codeforces.com/problemset/problem/913/A) | 900 | implementation, math | 49 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Jamie and Alarm Snooze](math/calculation/jamie-and-alarm-snooze/main.tz) | [916/A](https://codeforces.com/problemset/problem/916/A) | 900 | brute force, implementation, math | 254 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Links and Pearls](math/calculation/links-and-pearls/main.tz) | [980/A](https://codeforces.com/problemset/problem/980/A) | 900 | implementation, math | 69 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Circle Metro](math/calculation/circle-metro/main.tz) | [1169/A](https://codeforces.com/problemset/problem/1169/A) | 900 | implementation, math | 85 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Numbers](math/calculation/numbers-13-a/main.tz) | [13/A](https://codeforces.com/problemset/problem/13/A) | 1000 | implementation, math | 99 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Little Elephant and Function](math/calculation/little-elephant-and-function/main.tz) | [221/A](https://codeforces.com/problemset/problem/221/A) | 1000 | implementation, math | 34 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Buttons](math/calculation/buttons/main.tz) | [268/B](https://codeforces.com/problemset/problem/268/B) | 1000 | implementation, math | 24 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Dima and Friends](math/calculation/dima-and-friends/main.tz) | [272/A](https://codeforces.com/problemset/problem/272/A) | 1000 | implementation, math | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Dreamoon and Stairs](math/calculation/dreamoon-and-stairs/main.tz) | [476/A](https://codeforces.com/problemset/problem/476/A) | 1000 | implementation, math | 35 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Infinite Sequence](math/calculation/infinite-sequence-622-a/main.tz) | [622/A](https://codeforces.com/problemset/problem/622/A) | 1000 | implementation, math | 37 | 6 / 4.1 | 6 / 4.2 | 7 / 5.4 | 36 / 55 | 6 / 3.9 | 6 / 4.3 | 4 / 2.1 | 3 / 0.3 |
| [Tennis Tournament](math/calculation/tennis-tournament/main.tz) | [628/A](https://codeforces.com/problemset/problem/628/A) | 1000 | implementation, math | 38 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Round House](math/calculation/round-house/main.tz) | [659/A](https://codeforces.com/problemset/problem/659/A) | 1000 | implementation, math | 50 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Weather Tomorrow](math/calculation/weather-tomorrow/main.tz) | [847/M](https://codeforces.com/problemset/problem/847/M) | 1000 | implementation, math | 26 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Commentary Boxes](math/calculation/commentary-boxes/main.tz) | [990/A](https://codeforces.com/problemset/problem/990/A) | 1000 | implementation, math | 109 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Game 23](math/calculation/game-23/main.tz) | [1141/A](https://codeforces.com/problemset/problem/1141/A) | 1000 | implementation, math | 77 | 164 / 4.1 | 25 / 4.2 | 35 / 5.5 | 211 / 63 | 25 / 3.9 | 25 / 4.3 | 24 / 2.1 | 23 / 0.3 |
| [Копирование файлов I](math/calculation/i-1769-b1/main.tz) | [1769/B1](https://codeforces.com/problemset/problem/1769/B1) | 1000 | *special, brute force, implementation, math | 38 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Double Cola](math/calculation/double-cola/main.tz) | [82/A](https://codeforces.com/problemset/problem/82/A) | 1100 | implementation, math | 41 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Ternary Logic](math/calculation/ternary-logic/main.tz) | [136/B](https://codeforces.com/problemset/problem/136/B) | 1100 | implementation, math | 101 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Playing with Paper](math/calculation/playing-with-paper/main.tz) | [527/A](https://codeforces.com/problemset/problem/527/A) | 1100 | implementation, math | 46 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Meeting of Old Friends](math/calculation/meeting-of-old-friends/main.tz) | [714/A](https://codeforces.com/problemset/problem/714/A) | 1100 | implementation, math | 96 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Hexadecimal's Numbers](math/calculation/hexadecimals-numbers/main.tz) | [9/C](https://codeforces.com/problemset/problem/9/C) | 1200 | brute force, implementation, math | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Chess](math/calculation/chess/main.tz) | [38/B](https://codeforces.com/problemset/problem/38/B) | 1200 | brute force, implementation, math | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Flea travel](math/calculation/flea-travel/main.tz) | [55/A](https://codeforces.com/problemset/problem/55/A) | 1200 | implementation, math | 83 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Petya and Square](math/calculation/petya-and-square/main.tz) | [112/B](https://codeforces.com/problemset/problem/112/B) | 1200 | implementation, math | 33 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Tiling with Hexagons](math/calculation/tiling-with-hexagons/main.tz) | [216/A](https://codeforces.com/problemset/problem/216/A) | 1200 | implementation, math | 40 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Domino](math/calculation/domino/main.tz) | [353/A](https://codeforces.com/problemset/problem/353/A) | 1200 | implementation, math | 59 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vanya and Books](math/calculation/vanya-and-books/main.tz) | [552/B](https://codeforces.com/problemset/problem/552/B) | 1200 | implementation, math | 55 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Food on the Plane](math/calculation/food-on-the-plane/main.tz) | [725/B](https://codeforces.com/problemset/problem/725/B) | 1200 | implementation, math | 119 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [World Cup](math/calculation/world-cup/main.tz) | [931/B](https://codeforces.com/problemset/problem/931/B) | 1200 | constructive algorithms, implementation | 64 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Square Earth?](math/calculation/square-earth/main.tz) | [57/A](https://codeforces.com/problemset/problem/57/A) | 1300 | dfs and similar, greedy, implementation | 55 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Progress Bar](math/calculation/progress-bar/main.tz) | [71/B](https://codeforces.com/problemset/problem/71/B) | 1300 | implementation, math | 50 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Jzzhu and Sequences](math/calculation/jzzhu-and-sequences/main.tz) | [450/B](https://codeforces.com/problemset/problem/450/B) | 1300 | implementation, math | 74 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Dasha and friends](math/calculation/dasha-and-friends/main.tz) | [761/B](https://codeforces.com/problemset/problem/761/B) | 1300 | brute force, implementation, math | 134 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Maximize Sum of Digits](math/calculation/maximize-sum-of-digits/main.tz) | [770/B](https://codeforces.com/problemset/problem/770/B) | 1300 | *special, implementation, math | 278 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [2-3-numbers](math/calculation/2-3-numbers/main.tz) | [926/A](https://codeforces.com/problemset/problem/926/A) | 1300 | implementation, math | 53 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Lara Croft and the New Game](math/calculation/lara-croft-and-the-new-game/main.tz) | [976/B](https://codeforces.com/problemset/problem/976/B) | 1300 | implementation, math | 84 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Factory](math/calculation/factory/main.tz) | [485/A](https://codeforces.com/problemset/problem/485/A) | 1400 | implementation, math, matrices | 23 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Этажи](math/calculation/649-b/main.tz) | [649/B](https://codeforces.com/problemset/problem/649/B) | 1400 | constructive algorithms | 98 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Gabriel and Caterpillar](math/calculation/gabriel-and-caterpillar/main.tz) | [652/A](https://codeforces.com/problemset/problem/652/A) | 1400 | implementation, math | 76 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Make a Square](math/calculation/make-a-square/main.tz) | [962/C](https://codeforces.com/problemset/problem/962/C) | 1400 | brute force, implementation, math | 70 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 56 | 3 / 3.9 | 3 / 4.2 | 1 / 2.4 | 1 / 0.4 |
| [Gourmet Cat](math/calculation/gourmet-cat/main.tz) | [1154/C](https://codeforces.com/problemset/problem/1154/C) | 1400 | implementation, math | 56 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Trains](math/calculation/trains/main.tz) | [87/A](https://codeforces.com/problemset/problem/87/A) | 1500 | implementation, math | 57 | 5 / 4.1 | 5 / 4.2 | 5 / 5.4 | 39 / 57 | 6 / 3.9 | 5 / 4.2 | 2 / 2.1 | 2 / 0.4 |
| [Escape](math/calculation/escape/main.tz) | [148/B](https://codeforces.com/problemset/problem/148/B) | 1500 | implementation, math | 65 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 2.2 |
| [Music](math/calculation/music/main.tz) | [569/A](https://codeforces.com/problemset/problem/569/A) | 1500 | implementation, math | 33 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Pyramid of Glasses](math/calculation/pyramid-of-glasses/main.tz) | [676/B](https://codeforces.com/problemset/problem/676/B) | 1500 | implementation, math, math | 121 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Tram](math/calculation/tram/main.tz) | [746/C](https://codeforces.com/problemset/problem/746/C) | 1600 | constructive algorithms, implementation, math | 47 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [About Bacteria](math/calculation/about-bacteria/main.tz) | [198/A](https://codeforces.com/problemset/problem/198/A) | 1700 | implementation, math | 114 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Polo the Penguin and XOR operation](math/calculation/polo-the-penguin-and-xor-operation/main.tz) | [288/C](https://codeforces.com/problemset/problem/288/C) | 1700 | implementation, math | 23 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Rectangle Puzzle II](math/calculation/rectangle-puzzle-ii/main.tz) | [303/B](https://codeforces.com/problemset/problem/303/B) | 1700 | implementation, math | 56 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Continued Fractions](math/calculation/continued-fractions/main.tz) | [305/B](https://codeforces.com/problemset/problem/305/B) | 1700 | brute force, implementation, math | 49 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Guest From the Past](math/calculation/guest-from-the-past/main.tz) | [625/A](https://codeforces.com/problemset/problem/625/A) | 1700 | implementation, math | 83 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Harry Potter and Three Spells](math/calculation/harry-potter-and-three-spells/main.tz) | [65/A](https://codeforces.com/problemset/problem/65/A) | 1800 | implementation, math | 124 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Problem for Nazar](math/calculation/problem-for-nazar/main.tz) | [1151/C](https://codeforces.com/problemset/problem/1151/C) | 1800 | constructive algorithms, math | 46 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Mike and Frog](math/calculation/mike-and-frog/main.tz) | [547/A](https://codeforces.com/problemset/problem/547/A) | 2200 | brute force, greedy, implementation, math | 75 | 17 / 4.1 | 18 / 4.2 | 18 / 5.4 | 154 / 56 | 19 / 3.9 | 18 / 4.3 | 15 / 2.1 | 15 / 0.4 |
| [Knitting Batik](math/calculation/knitting-batik/main.tz) | [1575/K](https://codeforces.com/problemset/problem/1575/K) | 2200 | implementation, math | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |

### Implementation: text

Folder `implementation/text`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Super Agent](implementation/text/super-agent/main.tz) | [12/A](https://codeforces.com/problemset/problem/12/A) | 800 | implementation | 40 | 3 / 4.1 | 3 / 4.2 | 5 / 5.3 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Sleuth](implementation/text/sleuth/main.tz) | [49/A](https://codeforces.com/problemset/problem/49/A) | 800 | implementation | 35 | 3 / 4.1 | 4 / 4.2 | 4 / 5.3 | 27 / 55 | 4 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Ultra-Fast Mathematician](implementation/text/ultra-fast-mathematician/main.tz) | [61/A](https://codeforces.com/problemset/problem/61/A) | 800 | implementation | 102 | 3 / 4.1 | 4 / 4.2 | 5 / 5.3 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Nearly Lucky Number](implementation/text/nearly-lucky-number/main.tz) | [110/A](https://codeforces.com/problemset/problem/110/A) | 800 | implementation | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.3 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Ticket](implementation/text/lucky-ticket/main.tz) | [146/A](https://codeforces.com/problemset/problem/146/A) | 800 | implementation | 46 | 3 / 4.1 | 4 / 4.2 | 4 / 5.3 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Colorful Stones (Simplified Edition)](implementation/text/colorful-stones-simplified-edition/main.tz) | [265/A](https://codeforces.com/problemset/problem/265/A) | 800 | implementation | 19 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Stones on the Table](implementation/text/stones-on-the-table/main.tz) | [266/A](https://codeforces.com/problemset/problem/266/A) | 800 | implementation | 34 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Soroban](implementation/text/soroban/main.tz) | [363/A](https://codeforces.com/problemset/problem/363/A) | 800 | implementation | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Password Check](implementation/text/password-check/main.tz) | [411/A](https://codeforces.com/problemset/problem/411/A) | 800 | *special, implementation | 81 | 4 / 4.1 | 4 / 4.2 | 5 / 5.3 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Fox And Snake](implementation/text/fox-and-snake/main.tz) | [510/A](https://codeforces.com/problemset/problem/510/A) | 800 | implementation | 28 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Hulk](implementation/text/hulk/main.tz) | [705/A](https://codeforces.com/problemset/problem/705/A) | 800 | implementation | 21 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [King Moves](implementation/text/king-moves/main.tz) | [710/A](https://codeforces.com/problemset/problem/710/A) | 800 | implementation | 24 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [One-dimensional Japanese Crossword](implementation/text/one-dimensional-japanese-crossword/main.tz) | [721/A](https://codeforces.com/problemset/problem/721/A) | 800 | implementation | 54 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Text Volume](implementation/text/text-volume/main.tz) | [837/A](https://codeforces.com/problemset/problem/837/A) | 800 | implementation | 29 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Between the Offices](implementation/text/between-the-offices/main.tz) | [867/A](https://codeforces.com/problemset/problem/867/A) | 800 | implementation | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Word Correction](implementation/text/word-correction/main.tz) | [938/A](https://codeforces.com/problemset/problem/938/A) | 800 | implementation | 49 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [A+B?](implementation/text/a-b/main.tz) | [1772/A](https://codeforces.com/problemset/problem/1772/A) | 800 | implementation | 29 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Codecraft III](implementation/text/codecraft-iii/main.tz) | [45/A](https://codeforces.com/problemset/problem/45/A) | 900 | implementation | 25 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Rock-paper-scissors](implementation/text/rock-paper-scissors/main.tz) | [48/A](https://codeforces.com/problemset/problem/48/A) | 900 | implementation, schedules | 27 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [HQ9+](implementation/text/hq9/main.tz) | [133/A](https://codeforces.com/problemset/problem/133/A) | 900 | implementation | 85 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Collecting Beats is Fun](implementation/text/collecting-beats-is-fun/main.tz) | [373/A](https://codeforces.com/problemset/problem/373/A) | 900 | implementation | 27 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [George and Sleep](implementation/text/george-and-sleep/main.tz) | [387/A](https://codeforces.com/problemset/problem/387/A) | 900 | implementation | 47 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Squats](implementation/text/squats/main.tz) | [424/A](https://codeforces.com/problemset/problem/424/A) | 900 | implementation | 32 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [inc ARG](implementation/text/inc-arg/main.tz) | [465/A](https://codeforces.com/problemset/problem/465/A) | 900 | implementation | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Keyboard](implementation/text/keyboard/main.tz) | [474/A](https://codeforces.com/problemset/problem/474/A) | 900 | implementation | 31 | 3 / 4.1 | 3 / 4.2 | 4 / 5.3 | 27 / 55 | 4 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [A and B and Chess](implementation/text/a-and-b-and-chess/main.tz) | [519/A](https://codeforces.com/problemset/problem/519/A) | 900 | implementation | 65 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [New Year and Days](implementation/text/new-year-and-days/main.tz) | [611/A](https://codeforces.com/problemset/problem/611/A) | 900 | implementation | 38 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [The Time](implementation/text/the-time/main.tz) | [622/B](https://codeforces.com/problemset/problem/622/B) | 900 | implementation | 59 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Useless Toy](implementation/text/the-useless-toy/main.tz) | [834/A](https://codeforces.com/problemset/problem/834/A) | 900 | implementation | 47 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Reversing Encryption](implementation/text/reversing-encryption/main.tz) | [999/B](https://codeforces.com/problemset/problem/999/B) | 900 | implementation | 20 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Card Game](implementation/text/card-game/main.tz) | [106/A](https://codeforces.com/problemset/problem/106/A) | 1000 | implementation | 78 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Checking the Calendar](implementation/text/checking-the-calendar/main.tz) | [724/A](https://codeforces.com/problemset/problem/724/A) | 1000 | implementation | 68 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Grasshopper And the String](implementation/text/grasshopper-and-the-string/main.tz) | [733/A](https://codeforces.com/problemset/problem/733/A) | 1000 | implementation | 70 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Div. 64](implementation/text/div-64/main.tz) | [887/A](https://codeforces.com/problemset/problem/887/A) | 1000 | implementation | 98 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Middle of the Contest](implementation/text/middle-of-the-contest/main.tz) | [1133/A](https://codeforces.com/problemset/problem/1133/A) | 1000 | implementation | 66 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Bayan Bus](implementation/text/bayan-bus/main.tz) | [475/A](https://codeforces.com/problemset/problem/475/A) | 1100 | implementation | 35 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Digital Counter](implementation/text/digital-counter/main.tz) | [495/A](https://codeforces.com/problemset/problem/495/A) | 1100 | implementation | 29 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Coins](implementation/text/coins-47-b/main.tz) | [47/B](https://codeforces.com/problemset/problem/47/B) | 1200 | implementation | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Unary](implementation/text/unary/main.tz) | [133/B](https://codeforces.com/problemset/problem/133/B) | 1200 | implementation | 67 | 3 / 4.1 | 3 / 4.2 | 4 / 5.3 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [PawnChess](implementation/text/pawnchess/main.tz) | [592/A](https://codeforces.com/problemset/problem/592/A) | 1200 | implementation | 56 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Obtaining the String](implementation/text/obtaining-the-string/main.tz) | [1015/B](https://codeforces.com/problemset/problem/1015/B) | 1200 | implementation | 48 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [The Child and Homework](implementation/text/the-child-and-homework/main.tz) | [437/A](https://codeforces.com/problemset/problem/437/A) | 1300 | implementation | 35 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Tritonic Iridescence](implementation/text/tritonic-iridescence/main.tz) | [957/A](https://codeforces.com/problemset/problem/957/A) | 1300 | implementation | 45 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Vasya and Golden Ticket](implementation/text/vasya-and-golden-ticket/main.tz) | [1030/C](https://codeforces.com/problemset/problem/1030/C) | 1300 | implementation | 86 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Orange](implementation/text/orange/main.tz) | [290/D](https://codeforces.com/problemset/problem/290/D) | 1400 | *special, implementation | 44 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Draw Brackets!](implementation/text/draw-brackets/main.tz) | [770/D](https://codeforces.com/problemset/problem/770/D) | 1400 | *special, implementation | 40 | 3 / 4.2 | 4 / 4.2 | 4 / 5.4 | 29 / 56 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Tic-Tac-Toe](implementation/text/tic-tac-toe/main.tz) | [904/B](https://codeforces.com/problemset/problem/904/B) | 1400 | - | 20 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Death Stars (easy)](implementation/text/death-stars-easy/main.tz) | [958/A1](https://codeforces.com/problemset/problem/958/A1) | 1400 | implementation | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Martian Clock](implementation/text/martian-clock/main.tz) | [149/B](https://codeforces.com/problemset/problem/149/B) | 1600 | implementation | 77 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Buses Between Cities](implementation/text/buses-between-cities/main.tz) | [665/A](https://codeforces.com/problemset/problem/665/A) | 1600 | implementation | 31 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Game of chess unfinished](implementation/text/game-of-chess-unfinished/main.tz) | [42/B](https://codeforces.com/problemset/problem/42/B) | 1700 | implementation | 71 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [The Great Game](implementation/text/the-great-game/main.tz) | [409/A](https://codeforces.com/problemset/problem/409/A) | 1700 | *special | 35 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Reformat the String](implementation/text/reformat-the-string/main.tz) | [683/F](https://codeforces.com/problemset/problem/683/F) | 1800 | *special | 30 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Ace It!](implementation/text/ace-it/main.tz) | [656/F](https://codeforces.com/problemset/problem/656/F) | 1900 | *special | 33 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [You're a Professional](implementation/text/youre-a-professional/main.tz) | [656/G](https://codeforces.com/problemset/problem/656/G) | 1900 | *special | 33 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [The Fraction](implementation/text/the-fraction/main.tz) | [683/G](https://codeforces.com/problemset/problem/683/G) | 1900 | *special | 20 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Touchy-Feely Palindromes](implementation/text/touchy-feely-palindromes/main.tz) | [784/D](https://codeforces.com/problemset/problem/784/D) | 1900 | *special, implementation | 25 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Crossword](implementation/text/crossword/main.tz) | [47/C](https://codeforces.com/problemset/problem/47/C) | 2000 | implementation | 51 | 3 / 4.1 | 4 / 4.2 | 5 / 5.9 | 29 / 56 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Without Text](implementation/text/without-text/main.tz) | [656/C](https://codeforces.com/problemset/problem/656/C) | 2000 | *special | 39 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Rosetta Problem](implementation/text/rosetta-problem/main.tz) | [656/D](https://codeforces.com/problemset/problem/656/D) | 2100 | *special | 25 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Inverse Function](implementation/text/inverse-function/main.tz) | [39/G](https://codeforces.com/problemset/problem/39/G) | 2400 | implementation | 41 | 17 / 4.9 | 8 / 4.4 | 7 / 6.6 | 37 / 57 | 7 / 3.9 | 8 / 4.3 | 5 / 2.3 | 4 / 0.8 |
| [2 + 2 != 4](implementation/text/2-2-4/main.tz) | [952/F](https://codeforces.com/problemset/problem/952/F) | 2400 | - | 25 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |

### Implementation: lists

Folder `implementation/lists`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Presents](implementation/lists/presents/main.tz) | [136/A](https://codeforces.com/problemset/problem/136/A) | 800 | implementation | 101 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Arrival of the General](implementation/lists/arrival-of-the-general/main.tz) | [144/A](https://codeforces.com/problemset/problem/144/A) | 800 | implementation | 39 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Next Round](implementation/lists/next-round/main.tz) | [158/A](https://codeforces.com/problemset/problem/158/A) | 800 | *special, implementation | 50 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Good Matrix Elements](implementation/lists/good-matrix-elements/main.tz) | [177/A1](https://codeforces.com/problemset/problem/177/A1) | 800 | implementation | 17 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Is your horseshoe on the other hoof?](implementation/lists/is-your-horseshoe-on-the-other-hoof/main.tz) | [228/A](https://codeforces.com/problemset/problem/228/A) | 800 | implementation | 34 | 4 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Greg's Workout](implementation/lists/gregs-workout/main.tz) | [255/A](https://codeforces.com/problemset/problem/255/A) | 800 | implementation | 61 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Beautiful Matrix](implementation/lists/beautiful-matrix/main.tz) | [263/A](https://codeforces.com/problemset/problem/263/A) | 800 | implementation | 25 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sereja and Mugs](implementation/lists/sereja-and-mugs/main.tz) | [426/A](https://codeforces.com/problemset/problem/426/A) | 800 | implementation | 42 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Rewards](implementation/lists/rewards/main.tz) | [448/A](https://codeforces.com/problemset/problem/448/A) | 800 | implementation | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Bear and Reverse Radewoosh](implementation/lists/bear-and-reverse-radewoosh/main.tz) | [658/A](https://codeforces.com/problemset/problem/658/A) | 800 | implementation | 29 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Bear and Game](implementation/lists/bear-and-game/main.tz) | [673/A](https://codeforces.com/problemset/problem/673/A) | 800 | implementation | 34 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Bear and Five Cards](implementation/lists/bear-and-five-cards/main.tz) | [680/A](https://codeforces.com/problemset/problem/680/A) | 800 | constructive algorithms, implementation | 48 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Fingerprints](implementation/lists/fingerprints/main.tz) | [994/A](https://codeforces.com/problemset/problem/994/A) | 800 | implementation | 31 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Polycarp's Pockets](implementation/lists/polycarps-pockets/main.tz) | [1003/A](https://codeforces.com/problemset/problem/1003/A) | 800 | implementation | 37 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lights Out](implementation/lists/lights-out/main.tz) | [275/A](https://codeforces.com/problemset/problem/275/A) | 900 | implementation | 33 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Mashmokh and Lights](implementation/lists/mashmokh-and-lights/main.tz) | [415/A](https://codeforces.com/problemset/problem/415/A) | 900 | implementation | 31 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Contest](implementation/lists/contest/main.tz) | [501/A](https://codeforces.com/problemset/problem/501/A) | 900 | implementation | 40 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Alena's Schedule](implementation/lists/alenas-schedule/main.tz) | [586/A](https://codeforces.com/problemset/problem/586/A) | 900 | implementation | 60 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Arya and Bran](implementation/lists/arya-and-bran/main.tz) | [839/A](https://codeforces.com/problemset/problem/839/A) | 900 | implementation | 60 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Garden](implementation/lists/garden/main.tz) | [915/A](https://codeforces.com/problemset/problem/915/A) | 900 | implementation | 83 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Petr and Book](implementation/lists/petr-and-book/main.tz) | [139/A](https://codeforces.com/problemset/problem/139/A) | 1000 | implementation | 49 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Sereja and Coat Rack](implementation/lists/sereja-and-coat-rack/main.tz) | [368/A](https://codeforces.com/problemset/problem/368/A) | 1000 | implementation | 35 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Queue on Bus Stop](implementation/lists/queue-on-bus-stop/main.tz) | [435/A](https://codeforces.com/problemset/problem/435/A) | 1000 | implementation | 34 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Jzzhu and Children](implementation/lists/jzzhu-and-children/main.tz) | [450/A](https://codeforces.com/problemset/problem/450/A) | 1000 | implementation | 49 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Uncowed Forces](implementation/lists/uncowed-forces/main.tz) | [604/A](https://codeforces.com/problemset/problem/604/A) | 1000 | implementation | 57 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bear and Finding Criminals](implementation/lists/bear-and-finding-criminals/main.tz) | [680/B](https://codeforces.com/problemset/problem/680/B) | 1000 | constructive algorithms, implementation | 24 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Pupils Redistribution](implementation/lists/pupils-redistribution/main.tz) | [779/A](https://codeforces.com/problemset/problem/779/A) | 1000 | constructive algorithms, math | 81 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Unimodal Array](implementation/lists/unimodal-array/main.tz) | [831/A](https://codeforces.com/problemset/problem/831/A) | 1000 | implementation | 101 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Odds and Ends](implementation/lists/odds-and-ends/main.tz) | [849/A](https://codeforces.com/problemset/problem/849/A) | 1000 | implementation | 74 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [If at first you don't succeed...](implementation/lists/if-at-first-you-dont-succeed/main.tz) | [991/A](https://codeforces.com/problemset/problem/991/A) | 1000 | implementation | 76 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Roman and Browser](implementation/lists/roman-and-browser/main.tz) | [1100/A](https://codeforces.com/problemset/problem/1100/A) | 1000 | implementation | 85 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [TV Subscriptions (Easy Version)](implementation/lists/tv-subscriptions-easy-version/main.tz) | [1225/B1](https://codeforces.com/problemset/problem/1225/B1) | 1000 | implementation | 26 | 4 / 4.1 | 4 / 4.3 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [MUH and Sticks](implementation/lists/muh-and-sticks/main.tz) | [471/A](https://codeforces.com/problemset/problem/471/A) | 1100 | implementation | 29 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Initial Bet](implementation/lists/initial-bet/main.tz) | [478/A](https://codeforces.com/problemset/problem/478/A) | 1100 | implementation | 19 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Vitya in the Countryside](implementation/lists/vitya-in-the-countryside/main.tz) | [719/A](https://codeforces.com/problemset/problem/719/A) | 1100 | implementation | 56 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Chess Placing](implementation/lists/chess-placing/main.tz) | [985/A](https://codeforces.com/problemset/problem/985/A) | 1100 | implementation | 27 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Data Recovery](implementation/lists/data-recovery/main.tz) | [413/A](https://codeforces.com/problemset/problem/413/A) | 1200 | implementation | 68 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Magic Spheres](implementation/lists/magic-spheres/main.tz) | [606/A](https://codeforces.com/problemset/problem/606/A) | 1200 | implementation | 79 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Sagheer and Crossroads](implementation/lists/sagheer-and-crossroads/main.tz) | [812/A](https://codeforces.com/problemset/problem/812/A) | 1200 | implementation | 93 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Months and Years](implementation/lists/months-and-years/main.tz) | [899/B](https://codeforces.com/problemset/problem/899/B) | 1200 | implementation | 62 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Browser](implementation/lists/browser/main.tz) | [915/B](https://codeforces.com/problemset/problem/915/B) | 1300 | implementation | 229 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Soldier and Cards](implementation/lists/soldier-and-cards/main.tz) | [546/C](https://codeforces.com/problemset/problem/546/C) | 1400 | brute force, dfs and similar, games | 81 | 4 / 4.1 | 4 / 4.2 | 7 / 6.9 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 2 / 2.1 | 1 / 0.3 |
| [Square and Rectangles](implementation/lists/square-and-rectangles/main.tz) | [325/A](https://codeforces.com/problemset/problem/325/A) | 1500 | implementation | 68 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Lightsabers (easy)](implementation/lists/lightsabers-easy/main.tz) | [958/F1](https://codeforces.com/problemset/problem/958/F1) | 1500 | implementation | 69 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Ravioli Sort](implementation/lists/ravioli-sort/main.tz) | [952/C](https://codeforces.com/problemset/problem/952/C) | 1600 | implementation | 40 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Magnum Opus](implementation/lists/magnum-opus/main.tz) | [409/C](https://codeforces.com/problemset/problem/409/C) | 1700 | *special | 39 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [IQ Test](implementation/lists/iq-test-328-a/main.tz) | [328/A](https://codeforces.com/problemset/problem/328/A) | 1800 | implementation | 46 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [INTERCALC](implementation/lists/intercalc/main.tz) | [784/C](https://codeforces.com/problemset/problem/784/C) | 1800 | *special, implementation | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Out of Controls](implementation/lists/out-of-controls/main.tz) | [656/E](https://codeforces.com/problemset/problem/656/E) | 2000 | *special | 37 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |

### Implementation: numbers

Folder `implementation/numbers`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Blackjack](implementation/numbers/blackjack/main.tz) | [104/A](https://codeforces.com/problemset/problem/104/A) | 800 | implementation | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Epic Game](implementation/numbers/epic-game/main.tz) | [119/A](https://codeforces.com/problemset/problem/119/A) | 800 | implementation | 45 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Coder](implementation/numbers/coder/main.tz) | [384/A](https://codeforces.com/problemset/problem/384/A) | 800 | implementation | 8 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vanya and Cubes](implementation/numbers/vanya-and-cubes/main.tz) | [492/A](https://codeforces.com/problemset/problem/492/A) | 800 | implementation | 25 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 31 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Patrick and Shopping](implementation/numbers/patrick-and-shopping/main.tz) | [599/A](https://codeforces.com/problemset/problem/599/A) | 800 | implementation | 21 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Slime Combining](implementation/numbers/slime-combining/main.tz) | [618/A](https://codeforces.com/problemset/problem/618/A) | 800 | implementation | 27 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Summer Camp](implementation/numbers/summer-camp/main.tz) | [672/A](https://codeforces.com/problemset/problem/672/A) | 800 | implementation | 37 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mishka and Game](implementation/numbers/mishka-and-game/main.tz) | [703/A](https://codeforces.com/problemset/problem/703/A) | 800 | implementation | 69 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Bear and Big Brother](implementation/numbers/bear-and-big-brother/main.tz) | [791/A](https://codeforces.com/problemset/problem/791/A) | 800 | implementation | 62 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Tricky Alchemy](implementation/numbers/tricky-alchemy/main.tz) | [912/A](https://codeforces.com/problemset/problem/912/A) | 800 | implementation | 38 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Elevator or Stairs?](implementation/numbers/elevator-or-stairs/main.tz) | [1054/A](https://codeforces.com/problemset/problem/1054/A) | 800 | implementation | 61 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Snowball](implementation/numbers/snowball/main.tz) | [1099/A](https://codeforces.com/problemset/problem/1099/A) | 800 | implementation | 58 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Zoning Restrictions Again](implementation/numbers/zoning-restrictions-again/main.tz) | [1162/A](https://codeforces.com/problemset/problem/1162/A) | 800 | implementation | 29 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Nearest Interesting Number](implementation/numbers/nearest-interesting-number/main.tz) | [1183/A](https://codeforces.com/problemset/problem/1183/A) | 800 | implementation | 28 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vus the Cossack and a Contest](implementation/numbers/vus-the-cossack-and-a-contest/main.tz) | [1186/A](https://codeforces.com/problemset/problem/1186/A) | 800 | implementation | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Dislike of Threes](implementation/numbers/dislike-of-threes/main.tz) | [1560/A](https://codeforces.com/problemset/problem/1560/A) | 800 | implementation | 27 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Ilya and Bank Account](implementation/numbers/ilya-and-bank-account/main.tz) | [313/A](https://codeforces.com/problemset/problem/313/A) | 900 | implementation, number theory | 47 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Game With Sticks](implementation/numbers/game-with-sticks/main.tz) | [451/A](https://codeforces.com/problemset/problem/451/A) | 900 | implementation | 28 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lucky Year](implementation/numbers/lucky-year/main.tz) | [808/A](https://codeforces.com/problemset/problem/808/A) | 900 | implementation | 271 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Mister B and Book Reading](implementation/numbers/mister-b-and-book-reading/main.tz) | [820/A](https://codeforces.com/problemset/problem/820/A) | 900 | implementation | 110 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Chess For Three](implementation/numbers/chess-for-three/main.tz) | [893/A](https://codeforces.com/problemset/problem/893/A) | 900 | implementation | 37 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Life Without Zeros](implementation/numbers/life-without-zeros/main.tz) | [75/A](https://codeforces.com/problemset/problem/75/A) | 1000 | implementation | 43 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [New Year Candles](implementation/numbers/new-year-candles/main.tz) | [379/A](https://codeforces.com/problemset/problem/379/A) | 1000 | implementation | 32 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Seating On Bus](implementation/numbers/seating-on-bus/main.tz) | [660/B](https://codeforces.com/problemset/problem/660/B) | 1000 | implementation | 23 | 4 / 4.1 | 4 / 4.2 | 6 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Shell Game](implementation/numbers/shell-game/main.tz) | [777/A](https://codeforces.com/problemset/problem/777/A) | 1000 | constructive algorithms, implementation, math | 68 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Digits Sequence (Easy Edition)](implementation/numbers/digits-sequence-easy-edition/main.tz) | [1177/A](https://codeforces.com/problemset/problem/1177/A) | 1000 | implementation | 81 | 4 / 4.3 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Lucky Sum](implementation/numbers/lucky-sum/main.tz) | [121/A](https://codeforces.com/problemset/problem/121/A) | 1100 | implementation | 42 | 3 / 4.2 | 3 / 4.2 | 5 / 5.5 | 29 / 57 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Reachable Numbers](implementation/numbers/reachable-numbers/main.tz) | [1157/A](https://codeforces.com/problemset/problem/1157/A) | 1100 | implementation | 130 | 4 / 4.1 | 4 / 4.3 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Mysterious numbers - 1](implementation/numbers/mysterious-numbers-1/main.tz) | [171/A](https://codeforces.com/problemset/problem/171/A) | 1200 | *special, constructive algorithms | 41 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Cheap Travel](implementation/numbers/cheap-travel/main.tz) | [466/A](https://codeforces.com/problemset/problem/466/A) | 1200 | implementation | 19 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Little Elephant and Numbers](implementation/numbers/little-elephant-and-numbers/main.tz) | [221/B](https://codeforces.com/problemset/problem/221/B) | 1300 | implementation | 39 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Cloning Toys](implementation/numbers/cloning-toys/main.tz) | [922/A](https://codeforces.com/problemset/problem/922/A) | 1300 | implementation | 52 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Special Offer! Super Price 999 Bourles!](implementation/numbers/special-offer-super-price-999-bourles/main.tz) | [219/B](https://codeforces.com/problemset/problem/219/B) | 1400 | implementation | 102 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Mysterious strings](implementation/numbers/mysterious-strings/main.tz) | [290/A](https://codeforces.com/problemset/problem/290/A) | 1400 | *special, implementation | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Race Against Time](implementation/numbers/race-against-time/main.tz) | [868/B](https://codeforces.com/problemset/problem/868/B) | 1400 | implementation | 133 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Cola](implementation/numbers/cola/main.tz) | [44/B](https://codeforces.com/problemset/problem/44/B) | 1500 | implementation | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [QR code](implementation/numbers/qr-code/main.tz) | [290/B](https://codeforces.com/problemset/problem/290/B) | 1500 | *special, implementation | 36 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [A + B Strikes Back](implementation/numbers/a-b-strikes-back/main.tz) | [409/H](https://codeforces.com/problemset/problem/409/H) | 1500 | *special, brute force, constructive algorithms, dsu, implementation | 20 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Mysterious numbers - 2](implementation/numbers/mysterious-numbers-2/main.tz) | [171/G](https://codeforces.com/problemset/problem/171/G) | 1600 | *special | 15 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [The Same Calendar](implementation/numbers/the-same-calendar/main.tz) | [678/B](https://codeforces.com/problemset/problem/678/B) | 1600 | implementation | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Heidi and the Turing Test (Easy)](implementation/numbers/heidi-and-the-turing-test-easy/main.tz) | [1184/C1](https://codeforces.com/problemset/problem/1184/C1) | 1600 | implementation | 47 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Codeforces World Finals](implementation/numbers/codeforces-world-finals/main.tz) | [30/B](https://codeforces.com/problemset/problem/30/B) | 1700 | implementation | 82 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Frames](implementation/numbers/frames/main.tz) | [93/A](https://codeforces.com/problemset/problem/93/A) | 1700 | implementation | 170 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [A polyline](implementation/numbers/a-polyline/main.tz) | [171/H](https://codeforces.com/problemset/problem/171/H) | 1700 | *special, implementation | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Big Data](implementation/numbers/big-data/main.tz) | [409/D](https://codeforces.com/problemset/problem/409/D) | 1700 | *special | 16 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Kicker](implementation/numbers/kicker/main.tz) | [411/C](https://codeforces.com/problemset/problem/411/C) | 1700 | *special, implementation | 67 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Numbers Joke](implementation/numbers/numbers-joke/main.tz) | [784/A](https://codeforces.com/problemset/problem/784/A) | 1700 | *special | 30 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [000001](implementation/numbers/000001/main.tz) | [409/F](https://codeforces.com/problemset/problem/409/F) | 1900 | *special | 64 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Da Vinci Powers](implementation/numbers/da-vinci-powers/main.tz) | [656/A](https://codeforces.com/problemset/problem/656/A) | 1900 | *special | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Kids' Riddle](implementation/numbers/kids-riddle/main.tz) | [784/B](https://codeforces.com/problemset/problem/784/B) | 2000 | *special | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Shifting](implementation/numbers/shifting/main.tz) | [286/B](https://codeforces.com/problemset/problem/286/B) | 2200 | implementation | 16 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |

### Combinatorics: counting

Folder `combinatorics/counting`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Pasha and Stick](combinatorics/counting/pasha-and-stick/main.tz) | [610/A](https://codeforces.com/problemset/problem/610/A) | 1000 | combinatorics, math | 76 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Special Task](combinatorics/counting/special-task/main.tz) | [316/A1](https://codeforces.com/problemset/problem/316/A1) | 1100 | greedy | 40 | 4 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Tavas and SaDDas](combinatorics/counting/tavas-and-saddas/main.tz) | [535/B](https://codeforces.com/problemset/problem/535/B) | 1100 | bitmasks, brute force, combinatorics, implementation | 33 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Star](combinatorics/counting/star/main.tz) | [171/B](https://codeforces.com/problemset/problem/171/B) | 1300 | *special, combinatorics | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Not Wool Sequences](combinatorics/counting/not-wool-sequences/main.tz) | [238/A](https://codeforces.com/problemset/problem/238/A) | 1300 | constructive algorithms, math | 43 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Random Teams](combinatorics/counting/random-teams/main.tz) | [478/B](https://codeforces.com/problemset/problem/478/B) | 1300 | combinatorics, constructive algorithms, greedy, math | 26 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Chocolate](combinatorics/counting/chocolate/main.tz) | [617/B](https://codeforces.com/problemset/problem/617/B) | 1300 | combinatorics | 26 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Tiles](combinatorics/counting/tiles/main.tz) | [1178/C](https://codeforces.com/problemset/problem/1178/C) | 1300 | combinatorics, greedy, math | 18 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Permutations](combinatorics/counting/permutations/main.tz) | [124/B](https://codeforces.com/problemset/problem/124/B) | 1400 | brute force, combinatorics, implementation | 128 | 26 / 4.1 | 18 / 4.2 | 9 / 5.9 | 90 / 57 | 5 / 3.9 | 7 / 4.2 | 10 / 2.1 | 8 / 0.3 |
| [The World is a Theatre](combinatorics/counting/the-world-is-a-theatre/main.tz) | [131/C](https://codeforces.com/problemset/problem/131/C) | 1400 | combinatorics, math | 39 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Polo the Penguin and Houses](combinatorics/counting/polo-the-penguin-and-houses/main.tz) | [288/B](https://codeforces.com/problemset/problem/288/B) | 1500 | combinatorics | 30 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Kolya and Tanya](combinatorics/counting/kolya-and-tanya/main.tz) | [584/B](https://codeforces.com/problemset/problem/584/B) | 1500 | combinatorics | 42 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Alice and the List of Presents](combinatorics/counting/alice-and-the-list-of-presents/main.tz) | [1236/B](https://codeforces.com/problemset/problem/1236/B) | 1500 | combinatorics, math | 90 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Binary Search](combinatorics/counting/binary-search/main.tz) | [1436/C](https://codeforces.com/problemset/problem/1436/C) | 1500 | binary search, combinatorics | 80 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Quantity of Strings](combinatorics/counting/quantity-of-strings/main.tz) | [150/B](https://codeforces.com/problemset/problem/150/B) | 1600 | combinatorics, dfs and similar, graphs, math | 70 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Malek Dance Club](combinatorics/counting/malek-dance-club/main.tz) | [319/A](https://codeforces.com/problemset/problem/319/A) | 1600 | combinatorics, math | 29 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Ciel and Flowers](combinatorics/counting/ciel-and-flowers/main.tz) | [322/B](https://codeforces.com/problemset/problem/322/B) | 1600 | combinatorics, math | 40 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Challenge Pennants](combinatorics/counting/challenge-pennants/main.tz) | [630/G](https://codeforces.com/problemset/problem/630/G) | 1600 | combinatorics, math | 15 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Tennis Championship](combinatorics/counting/tennis-championship/main.tz) | [735/C](https://codeforces.com/problemset/problem/735/C) | 1600 | combinatorics, constructive algorithms, greedy, math | 63 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [New Year and Permutation](combinatorics/counting/new-year-and-permutation/main.tz) | [1284/C](https://codeforces.com/problemset/problem/1284/C) | 1600 | combinatorics, math | 40 | 7 / 6.9 | 6 / 6.7 | 8 / 12 | 44 / 62 | 6 / 8.3 | 6 / 6.8 | 3 / 3.9 | 3 / 2.5 |
| [Mike and Chocolate Thieves](combinatorics/counting/mike-and-chocolate-thieves/main.tz) | [689/C](https://codeforces.com/problemset/problem/689/C) | 1700 | binary search, combinatorics, math | 54 | 16 / 4.1 | 15 / 4.2 | 17 / 5.4 | 38 / 57 | 15 / 3.9 | 15 / 4.2 | 14 / 2.1 | 13 / 0.4 |
| [Beautiful Numbers](combinatorics/counting/beautiful-numbers/main.tz) | [300/C](https://codeforces.com/problemset/problem/300/C) | 1800 | brute force, combinatorics | 32 | 17 / 26 | 14 / 19 | 22 / 42 | 102 / 91 | 12 / 19 | 12 / 19 | 11 / 17 | 11 / 17 |
| [The Wall (medium)](combinatorics/counting/the-wall-medium/main.tz) | [690/D2](https://codeforces.com/problemset/problem/690/D2) | 1800 | combinatorics | 22 | 13 / 19 | 11 / 17 | 17 / 35 | 77 / 78 | 10 / 14 | 9 / 14 | 8 / 13 | 7 / 14 |
| [Ralph And His Magic Field](combinatorics/counting/ralph-and-his-magic-field/main.tz) | [894/B](https://codeforces.com/problemset/problem/894/B) | 1800 | combinatorics, constructive algorithms, math, number theory | 29 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bus Number](combinatorics/counting/bus-number/main.tz) | [991/E](https://codeforces.com/problemset/problem/991/E) | 1800 | brute force, combinatorics, math | 61 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Array](combinatorics/counting/array/main.tz) | [57/C](https://codeforces.com/problemset/problem/57/C) | 1900 | combinatorics, math | 54 | 5 / 7.1 | 5 / 6.8 | 7 / 13 | 38 / 63 | 4 / 5.5 | 4 / 5.9 | 2 / 4.1 | 2 / 2.7 |
| [Lucky Permutation](combinatorics/counting/lucky-permutation-121-c/main.tz) | [121/C](https://codeforces.com/problemset/problem/121/C) | 1900 | brute force, combinatorics, number theory | 64 | 3 / 4.2 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Kyoya and Permutation](combinatorics/counting/kyoya-and-permutation/main.tz) | [553/B](https://codeforces.com/problemset/problem/553/B) | 1900 | binary search, combinatorics, constructive algorithms, greedy, implementation, math | 65 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Playing with Superglue](combinatorics/counting/playing-with-superglue/main.tz) | [176/C](https://codeforces.com/problemset/problem/176/C) | 2000 | combinatorics, constructive algorithms | 119 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Maxim and Matrix](combinatorics/counting/maxim-and-matrix/main.tz) | [261/C](https://codeforces.com/problemset/problem/261/C) | 2000 | constructive algorithms, dp, math | 45 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Modular Stability](combinatorics/counting/modular-stability/main.tz) | [1359/E](https://codeforces.com/problemset/problem/1359/E) | 2000 | combinatorics, math, number theory | 15 | 11 / 14 | 10 / 12 | 16 / 25 | 76 / 79 | 9 / 11 | 8 / 11 | 7 / 9.7 | 8 / 8.9 |
| [Narrow Paths](combinatorics/counting/narrow-paths/main.tz) | [1958/F](https://codeforces.com/problemset/problem/1958/F) | 2000 | *special, combinatorics | 14 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [White, Black and White Again](combinatorics/counting/white-black-and-white-again/main.tz) | [306/C](https://codeforces.com/problemset/problem/306/C) | 2100 | combinatorics, number theory | 31 | 4 / 4.3 | 4 / 4.2 | 5 / 5.7 | 30 / 56 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Vasily the Bear and Beautiful Strings](combinatorics/counting/vasily-the-bear-and-beautiful-strings/main.tz) | [336/D](https://codeforces.com/problemset/problem/336/D) | 2100 | combinatorics, math, number theory | 94 | 7 / 8.4 | 6 / 7.3 | 9 / 14 | 46 / 66 | 5 / 6.5 | 5 / 6.8 | 3 / 5.1 | 3 / 3.6 |
| [GukiZ and Binary Operations](combinatorics/counting/gukiz-and-binary-operations/program.tz) | [551/D](https://codeforces.com/problemset/problem/551/D) | 2100 | combinatorics | 70 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lengthening Sticks](combinatorics/counting/lengthening-sticks/main.tz) | [571/A](https://codeforces.com/problemset/problem/571/A) | 2100 | combinatorics, implementation, math | 43 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 34 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 2 / 0.4 |
| [Height All the Same](combinatorics/counting/height-all-the-same/main.tz) | [1332/E](https://codeforces.com/problemset/problem/1332/E) | 2100 | combinatorics, constructive algorithms, math, matrices | 58 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Carry Bit](combinatorics/counting/carry-bit/main.tz) | [1761/D](https://codeforces.com/problemset/problem/1761/D) | 2100 | combinatorics, math | 43 | 28 / 33 | 23 / 27 | 30 / 57 | 260 / 133 | 21 / 28 | 21 / 28 | 19 / 25 | 18 / 24 |
| [Happy Sets](combinatorics/counting/happy-sets/main.tz) | [1866/H](https://codeforces.com/problemset/problem/1866/H) | 2100 | combinatorics | 20 | 24 / 8.4 | 22 / 7.2 | 20 / 14 | 233 / 66 | 14 / 6.5 | 14 / 6.8 | 27 / 5.2 | 30 / 3.6 |
| [Product transformation](combinatorics/counting/product-transformation/main.tz) | [852/F](https://codeforces.com/problemset/problem/852/F) | 2200 | combinatorics, math, number theory | 9 | 6 / 10 | 6 / 8.7 | 9 / 17 | 36 / 70 | 7 / 12 | 6 / 8.7 | 3 / 5.7 | 3 / 5.1 |
| [Devu and Flowers](combinatorics/counting/devu-and-flowers/main.tz) | [451/E](https://codeforces.com/problemset/problem/451/E) | 2300 | bitmasks, combinatorics, number theory | 72 | 78 / 4.1 | 83 / 4.2 | 97 / 5.4 | 599 / 57 | 77 / 3.9 | 91 / 4.2 | 83 / 2.2 | 90 / 0.4 |
| [LCM Sum (easy version)](combinatorics/counting/lcm-sum-easy-version/main.tz) | [1712/E1](https://codeforces.com/problemset/problem/1712/E1) | 2300 | binary search, brute force, combinatorics, math, number theory, two pointers | 17 | 10 / 5.2 | 12 / 5.2 | 12 / 11 | 54 / 58 | 10 / 4.9 | 10 / 5.3 | 14 / 3.7 | 8 / 1.8 |
| [Partial Sorting](combinatorics/counting/partial-sorting/main.tz) | [1768/E](https://codeforces.com/problemset/problem/1768/E) | 2300 | combinatorics, math, number theory | 45 | 53 / 58 | 45 / 59 | 57 / 114 | 300 / 179 | 36 / 49 | 37 / 50 | 35 / 49 | 35 / 48 |
| [Sky Full of Stars](combinatorics/counting/sky-full-of-stars/main.tz) | [997/C](https://codeforces.com/problemset/problem/997/C) | 2500 | combinatorics, math | 42 | 144 / 26 | 141 / 19 | 179 / 42 | 1743 / 91 | 139 / 19 | 133 / 19 | 186 / 17 | 169 / 17 |
| [Omkar and Akmar](combinatorics/counting/omkar-and-akmar/main.tz) | [1536/F](https://codeforces.com/problemset/problem/1536/F) | 2600 | chinese remainder theorem, combinatorics, constructive algorithms, fft, games, geometry, math, meet-in-the-middle, string suffix structures | 86 | 36 / 26 | 33 / 19 | 40 / 42 | 321 / 91 | 31 / 19 | 28 / 19 | 40 / 17 | 31 / 17 |
| [Sleeping](combinatorics/counting/sleeping/main.tz) | [113/E](https://codeforces.com/problemset/problem/113/E) | 2700 | combinatorics, implementation, math | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Ever-Hungry Krakozyabra](combinatorics/counting/ever-hungry-krakozyabra/main.tz) | [833/C](https://codeforces.com/problemset/problem/833/C) | 2700 | brute force, combinatorics, greedy, math | 82 | 101 / 4.1 | 76 / 4.2 | 77 / 5.4 | 193 / 56 | 79 / 3.9 | 85 / 4.2 | 78 / 2.2 | 69 / 0.3 |
| [Airplane Arrangements](combinatorics/counting/airplane-arrangements/main.tz) | [838/D](https://codeforces.com/problemset/problem/838/D) | 2700 | math, number theory | 65 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Matrix Rank (Easy Version)](combinatorics/counting/matrix-rank-easy-version/main.tz) | [1916/H1](https://codeforces.com/problemset/problem/1916/H1) | 2700 | brute force, combinatorics, dp, math, matrices | 11 | 4 / 4.3 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.4 | 1 / 0.7 |
| [Matrix Rank (Hard Version)](combinatorics/counting/matrix-rank-hard-version/main.tz) | [1916/H2](https://codeforces.com/problemset/problem/1916/H2) | 2700 | combinatorics, dp, math, matrices, string suffix structures | 5 | 4 / 4.3 | 4 / 4.2 | 5 / 5.4 | 31 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.4 | 1 / 0.7 |
| [Festival Organization](combinatorics/counting/festival-organization/main.tz) | [717/A](https://codeforces.com/problemset/problem/717/A) | 2900 | combinatorics, math, number theory | 80 | 25 / 4.1 | 17 / 4.2 | 18 / 5.7 | 159 / 60 | 17 / 3.9 | 18 / 4.3 | 14 / 2.3 | 16 / 2.5 |
| [Nephren Runs a Cinema](combinatorics/counting/nephren-runs-a-cinema/main.tz) | [896/D](https://codeforces.com/problemset/problem/896/D) | 2900 | chinese remainder theorem, combinatorics, math, number theory | 56 | 31 / 20 | 22 / 20 | 24 / 41 | 412 / 232 | 27 / 22 | 22 / 20 | 19 / 17 | 17 / 18 |
| [A Creative Cutout](combinatorics/counting/a-creative-cutout/main.tz) | [933/D](https://codeforces.com/problemset/problem/933/D) | 2900 | brute force, combinatorics, math | 53 | 34 / 32 | 27 / 29 | 43 / 68 | 306 / 154 | 33 / 36 | 28 / 27 | 20 / 25 | 22 / 24 |
| [Weak Subsequence](combinatorics/counting/weak-subsequence/main.tz) | [135/E](https://codeforces.com/problemset/problem/135/E) | 3000 | combinatorics | 101 | 187 / 26 | 184 / 19 | 218 / 38 | 1813 / 90 | 151 / 19 | 182 / 19 | 223 / 18 | 237 / 17 |
| [Minimums or Medians](combinatorics/counting/minimums-or-medians/main.tz) | [1784/F](https://codeforces.com/problemset/problem/1784/F) | 3400 | - | 95 | 20 / 26 | 17 / 19 | 24 / 44 | 127 / 91 | 15 / 19 | 14 / 19 | 13 / 17 | 14 / 17 |

### Combinatorics: with DP

Folder `combinatorics/with-dp`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Mashmokh and ACM](combinatorics/with-dp/mashmokh-and-acm/main.tz) | [414/B](https://codeforces.com/problemset/problem/414/B) | 1400 | combinatorics, dp, number theory | 65 | 24 / 4.2 | 30 / 4.2 | 32 / 11 | 89 / 59 | 25 / 3.9 | 25 / 4.3 | 39 / 2.2 | 26 / 0.4 |
| [Little Elephant and Interval](combinatorics/with-dp/little-elephant-and-interval/main.tz) | [204/A](https://codeforces.com/problemset/problem/204/A) | 1500 | binary search, combinatorics, dp | 62 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Colorful Bricks](combinatorics/with-dp/colorful-bricks/main.tz) | [1081/C](https://codeforces.com/problemset/problem/1081/C) | 1500 | combinatorics, dp, math | 47 | 3 / 4.2 | 4 / 4.2 | 4 / 5.5 | 32 / 56 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Ayoub and Lost Array](combinatorics/with-dp/ayoub-and-lost-array/main.tz) | [1105/C](https://codeforces.com/problemset/problem/1105/C) | 1500 | combinatorics, dp, math | 32 | 7 / 4.1 | 5 / 4.2 | 8 / 5.4 | 80 / 57 | 5 / 3.9 | 6 / 4.2 | 2 / 2.1 | 2 / 0.3 |
| [Playoff](combinatorics/with-dp/playoff/main.tz) | [1767/D](https://codeforces.com/problemset/problem/1767/D) | 1500 | combinatorics, constructive algorithms, dp, greedy, math | 26 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Almost Identity Permutations](combinatorics/with-dp/almost-identity-permutations/main.tz) | [888/D](https://codeforces.com/problemset/problem/888/D) | 1600 | combinatorics, dp, math | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Robbers' watch](combinatorics/with-dp/robbers-watch/main.tz) | [685/A](https://codeforces.com/problemset/problem/685/A) | 1700 | brute force, combinatorics, dp, math | 39 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [New Year and the Permutation Concatenation](combinatorics/with-dp/new-year-and-the-permutation-concatenation/main.tz) | [1091/D](https://codeforces.com/problemset/problem/1091/D) | 1700 | combinatorics, dp, math | 30 | 6 / 4.1 | 7 / 4.2 | 7 / 5.4 | 55 / 56 | 6 / 3.9 | 6 / 4.3 | 3 / 2.1 | 3 / 0.4 |
| [Ivan the Fool and the Probability Theory](combinatorics/with-dp/ivan-the-fool-and-the-probability-theory/main.tz) | [1239/A](https://codeforces.com/problemset/problem/1239/A) | 1700 | combinatorics, dp, math | 28 | 4 / 5.5 | 4 / 4.2 | 5 / 5.4 | 32 / 58 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Moamen and XOR](combinatorics/with-dp/moamen-and-xor/main.tz) | [1557/C](https://codeforces.com/problemset/problem/1557/C) | 1700 | bitmasks, combinatorics, dp, math, matrices | 61 | 6 / 4.1 | 6 / 4.2 | 7 / 5.5 | 66 / 56 | 6 / 3.9 | 6 / 4.2 | 4 / 2.2 | 3 / 0.3 |
| [Bots](combinatorics/with-dp/bots/main.tz) | [575/H](https://codeforces.com/problemset/problem/575/H) | 1800 | combinatorics, dp, math, number theory | 20 | 26 / 40 | 23 / 35 | 35 / 72 | 156 / 132 | 20 / 34 | 18 / 34 | 17 / 32 | 16 / 31 |
| [The Intriguing Obsession](combinatorics/with-dp/the-intriguing-obsession/main.tz) | [869/C](https://codeforces.com/problemset/problem/869/C) | 1800 | combinatorics, dp, math | 30 | 4 / 4.3 | 4 / 4.2 | 5 / 5.8 | 30 / 56 | 3 / 3.9 | 4 / 4.2 | 1 / 2.3 | 1 / 0.4 |
| [Count The Blocks](combinatorics/with-dp/count-the-blocks/main.tz) | [1327/E](https://codeforces.com/problemset/problem/1327/E) | 1800 | combinatorics, dp, math | 16 | 3 / 4.2 | 4 / 4.2 | 5 / 5.5 | 30 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.3 | 1 / 0.5 |
| [Numbers](combinatorics/with-dp/numbers-213-b/main.tz) | [213/B](https://codeforces.com/problemset/problem/213/B) | 1900 | combinatorics, dp | 91 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 38 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Table](combinatorics/with-dp/table/main.tz) | [232/B](https://codeforces.com/problemset/problem/232/B) | 1900 | bitmasks, combinatorics, dp, math | 112 | 113 / 4.3 | 111 / 4.2 | 127 / 10 | 1042 / 63 | 113 / 3.9 | 110 / 4.2 | 113 / 2.3 | 120 / 0.5 |
| [Little Elephant and Elections](combinatorics/with-dp/little-elephant-and-elections/main.tz) | [258/B](https://codeforces.com/problemset/problem/258/B) | 1900 | brute force, combinatorics, dp | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Permutation Sum](combinatorics/with-dp/permutation-sum/main.tz) | [285/D](https://codeforces.com/problemset/problem/285/D) | 1900 | bitmasks, combinatorics, dp, implementation, meet-in-the-middle | 16 | 1277 / 4.1 | 1664 / 4.2 | 2479 / 5.5 | 2322 / 55 | 1634 / 3.9 | 1530 / 4.2 | 1700 / 2.2 | 2083 / 0.3 |
| [Riding in a Lift](combinatorics/with-dp/riding-in-a-lift/main.tz) | [479/E](https://codeforces.com/problemset/problem/479/E) | 1900 | combinatorics, dp | 69 | 115 / 4.3 | 140 / 4.2 | 129 / 42 | 229 / 71 | 96 / 3.9 | 144 / 4.4 | 103 / 2.3 | 88 / 0.5 |
| [Symmetric and Transitive](combinatorics/with-dp/symmetric-and-transitive/main.tz) | [568/B](https://codeforces.com/problemset/problem/568/B) | 1900 | combinatorics, dp, math | 32 | 24 / 4.3 | 24 / 4.2 | 38 / 11 | 75 / 71 | 42 / 4.2 | 43 / 4.3 | 21 / 2.3 | 20 / 0.4 |
| [Games with Rectangle](combinatorics/with-dp/games-with-rectangle/main.tz) | [128/C](https://codeforces.com/problemset/problem/128/C) | 2000 | combinatorics, dp | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Roman and Numbers](combinatorics/with-dp/roman-and-numbers/main.tz) | [401/D](https://codeforces.com/problemset/problem/401/D) | 2000 | bitmasks, brute force, combinatorics, dp, number theory | 81 | 22 / 24 | 30 / 24 | 35 / 26 | 73 / 100 | 26 / 23 | 23 / 24 | 28 / 22 | 21 / 20 |
| [Unusual Sequences](combinatorics/with-dp/unusual-sequences/main.tz) | [900/D](https://codeforces.com/problemset/problem/900/D) | 2000 | bitmasks, combinatorics, dp, math, number theory | 25 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Roman Digits](combinatorics/with-dp/roman-digits/main.tz) | [997/B](https://codeforces.com/problemset/problem/997/B) | 2000 | brute force, combinatorics, dp, greedy, math | 42 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Doremy's Pegging Game](combinatorics/with-dp/doremys-pegging-game/main.tz) | [1764/D](https://codeforces.com/problemset/problem/1764/D) | 2000 | combinatorics, dp, math | 44 | 20 / 4.3 | 21 / 4.2 | 21 / 5.7 | 192 / 57 | 20 / 3.9 | 21 / 4.2 | 18 / 2.2 | 19 / 0.4 |
| [Periodical Numbers](combinatorics/with-dp/periodical-numbers/main.tz) | [215/E](https://codeforces.com/problemset/problem/215/E) | 2100 | combinatorics, dp, number theory | 47 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Inverse Coloring](combinatorics/with-dp/inverse-coloring/main.tz) | [1027/E](https://codeforces.com/problemset/problem/1027/E) | 2100 | combinatorics, dp, math | 41 | 19 / 4.1 | 8 / 4.2 | 19 / 10 | 55 / 57 | 8 / 3.9 | 20 / 4.2 | 4 / 2.1 | 8 / 0.4 |
| [Playlist for Polycarp (easy version)](combinatorics/with-dp/playlist-for-polycarp-easy-version/main.tz) | [1185/G1](https://codeforces.com/problemset/problem/1185/G1) | 2100 | bitmasks, combinatorics, dp | 109 | 5 / 5.2 | 8 / 4.7 | 11 / 6.5 | 42 / 61 | 9 / 4.4 | 9 / 4.7 | 6 / 3.0 | 6 / 1.3 |
| [Common Number](combinatorics/with-dp/common-number/main.tz) | [1271/E](https://codeforces.com/problemset/problem/1271/E) | 2100 | binary search, combinatorics, dp, math | 101 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Arena](combinatorics/with-dp/arena/main.tz) | [1606/E](https://codeforces.com/problemset/problem/1606/E) | 2100 | combinatorics, dp, math | 87 | 49 / 6.1 | 51 / 5.9 | 56 / 8.7 | 310 / 60 | 52 / 5.6 | 51 / 6.2 | 49 / 4.0 | 55 / 4.9 |
| [Memory and Scores](combinatorics/with-dp/memory-and-scores/main.tz) | [712/D](https://codeforces.com/problemset/problem/712/D) | 2200 | combinatorics, dp, math | 67 | 199 / 9.9 | 132 / 9.8 | 132 / 22 | 330 / 158 | 206 / 9.5 | 182 / 9.8 | 109 / 8.1 | 103 / 6.4 |
| [Minibuses on Venus (easy version)](combinatorics/with-dp/minibuses-on-venus-easy-version/main.tz) | [1808/E1](https://codeforces.com/problemset/problem/1808/E1) | 2200 | combinatorics, divide and conquer, dp | 62 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Combinatorics Problem](combinatorics/with-dp/combinatorics-problem/main.tz) | [1832/E](https://codeforces.com/problemset/problem/1832/E) | 2200 | brute force, combinatorics, dp | 21 | 79 / 4.1 | 64 / 4.2 | 57 / 5.4 | 7438 / 59 | 52 / 3.9 | 51 / 4.2 | 64 / 2.1 | 57 / 0.4 |
| [Petya and Coloring](combinatorics/with-dp/petya-and-coloring/main.tz) | [111/D](https://codeforces.com/problemset/problem/111/D) | 2300 | combinatorics, dp | 41 | 35 / 26 | 28 / 19 | 35 / 42 | 284 / 91 | 23 / 19 | 22 / 19 | 29 / 17 | 26 / 17 |
| [Axis Walking](combinatorics/with-dp/axis-walking/main.tz) | [327/E](https://codeforces.com/problemset/problem/327/E) | 2300 | bitmasks, combinatorics, constructive algorithms, dp, meet-in-the-middle | 50 | 160 / 132 | 113 / 132 | 154 / 135 | 305 / 183 | 145 / 133 | 113 / 132 | 100 / 130 | 125 / 128 |
| [Segment Sum](combinatorics/with-dp/segment-sum/main.tz) | [1073/E](https://codeforces.com/problemset/problem/1073/E) | 2300 | bitmasks, combinatorics, dp, math | 65 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 44 / 58 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Natasha, Sasha and the Prefix Sums](combinatorics/with-dp/natasha-sasha-and-the-prefix-sums/main.tz) | [1204/E](https://codeforces.com/problemset/problem/1204/E) | 2300 | combinatorics, dp, math, number theory | 36 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Another Filling the Grid](combinatorics/with-dp/another-filling-the-grid/main.tz) | [1228/E](https://codeforces.com/problemset/problem/1228/E) | 2300 | combinatorics, dp, math | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Sheet Music](combinatorics/with-dp/sheet-music/main.tz) | [2041/H](https://codeforces.com/problemset/problem/2041/H) | 2300 | combinatorics, dp, math | 17 | 26 / 30 | 21 / 28 | 31 / 62 | 155 / 110 | 21 / 31 | 18 / 28 | 18 / 25 | 17 / 24 |
| [Greg and Caves](combinatorics/with-dp/greg-and-caves/main.tz) | [295/D](https://codeforces.com/problemset/problem/295/D) | 2400 | combinatorics, dp | 33 | 31 / 35 | 35 / 36 | 39 / 38 | 153 / 87 | 34 / 35 | 36 / 35 | 28 / 33 | 27 / 32 |
| [Maximum Element](combinatorics/with-dp/maximum-element/main.tz) | [886/E](https://codeforces.com/problemset/problem/886/E) | 2400 | combinatorics, dp, math | 41 | 32 / 41 | 74 / 28 | 101 / 59 | 196 / 125 | 91 / 31 | 71 / 28 | 121 / 25 | 85 / 24 |
| [Team Work](combinatorics/with-dp/team-work/main.tz) | [932/E](https://codeforces.com/problemset/problem/932/E) | 2400 | combinatorics, dp, math | 50 | 16 / 4.1 | 12 / 4.2 | 14 / 5.4 | 183 / 56 | 12 / 3.9 | 12 / 4.3 | 12 / 2.2 | 11 / 0.4 |
| [Fibonacci String Subsequences](combinatorics/with-dp/fibonacci-string-subsequences/main.tz) | [946/F](https://codeforces.com/problemset/problem/946/F) | 2400 | combinatorics, dp, matrices | 58 | 43 / 4.5 | 20 / 4.3 | 23 / 11 | 217 / 62 | 16 / 3.9 | 20 / 4.4 | 16 / 2.4 | 20 / 0.5 |
| [Jee, You See?](combinatorics/with-dp/jee-you-see/main.tz) | [1670/F](https://codeforces.com/problemset/problem/1670/F) | 2400 | bitmasks, combinatorics, dp | 52 | 200 / 4.2 | 215 / 4.2 | 163 / 7.5 | 2477 / 59 | 156 / 3.9 | 167 / 4.3 | 234 / 2.2 | 226 / 0.4 |
| [Wooden Spoon](combinatorics/with-dp/wooden-spoon/main.tz) | [1784/D](https://codeforces.com/problemset/problem/1784/D) | 2400 | combinatorics, dp | 10 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Igor and Interesting Numbers](combinatorics/with-dp/igor-and-interesting-numbers/main.tz) | [747/F](https://codeforces.com/problemset/problem/747/F) | 2500 | brute force, combinatorics, dp, math | 102 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 2.2 |
| [Ehab and the Expected GCD Problem](combinatorics/with-dp/ehab-and-the-expected-gcd-problem/main.tz) | [1174/E](https://codeforces.com/problemset/problem/1174/E) | 2500 | combinatorics, dp, math, number theory | 70 | 220 / 4.1 | 65 / 4.2 | 143 / 5.4 | 1236 / 57 | 118 / 3.9 | 66 / 4.3 | 73 / 2.1 | 88 / 0.4 |
| [Baby Ehab Plays with Permutations](combinatorics/with-dp/baby-ehab-plays-with-permutations/main.tz) | [1516/E](https://codeforces.com/problemset/problem/1516/E) | 2500 | combinatorics, dp, math | 35 | 4 / 4.8 | 4 / 4.4 | 5 / 6.1 | 39 / 60 | 4 / 4.1 | 4 / 4.7 | 1 / 2.8 | 1 / 1.0 |
| [Minibuses on Venus (medium version)](combinatorics/with-dp/minibuses-on-venus-medium-version/main.tz) | [1808/E2](https://codeforces.com/problemset/problem/1808/E2) | 2500 | combinatorics, divide and conquer, dp, matrices | 88 | 7 / 4.1 | 7 / 4.2 | 8 / 5.6 | 38 / 58 | 7 / 3.9 | 7 / 4.3 | 4 / 2.1 | 4 / 0.3 |
| [Triangles](combinatorics/with-dp/triangles/main.tz) | [15/E](https://codeforces.com/problemset/problem/15/E) | 2600 | combinatorics, dp | 60 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 42 / 56 | 5 / 3.9 | 5 / 4.2 | 2 / 2.1 | 2 / 0.3 |
| [Number Challenge](combinatorics/with-dp/number-challenge/main.tz) | [235/E](https://codeforces.com/problemset/problem/235/E) | 2600 | combinatorics, dp, implementation, math, number theory | 102 | 105 / 4.1 | 93 / 4.2 | 195 / 5.5 | 319 / 58 | 141 / 3.9 | 170 / 4.2 | 94 / 2.2 | 105 / 0.3 |
| [Positions in Permutations](combinatorics/with-dp/positions-in-permutations/main.tz) | [285/E](https://codeforces.com/problemset/problem/285/E) | 2600 | combinatorics, dp, math | 49 | 16 / 4.2 | 8 / 4.3 | 13 / 11 | 64 / 71 | 7 / 3.9 | 8 / 4.4 | 4 / 2.2 | 4 / 0.4 |
| [Playlist for Polycarp (hard version)](combinatorics/with-dp/playlist-for-polycarp-hard-version/main.tz) | [1185/G2](https://codeforces.com/problemset/problem/1185/G2) | 2600 | combinatorics, dp | 105 | 94 / 17 | 37 / 17 | 47 / 20 | 190 / 72 | 43 / 17 | 40 / 17 | 28 / 15 | 37 / 14 |
| [Vasily the Bear and Painting Square](combinatorics/with-dp/vasily-the-bear-and-painting-square/main.tz) | [336/E](https://codeforces.com/problemset/problem/336/E) | 2700 | bitmasks, combinatorics, dp, implementation | 50 | 183 / 4.2 | 140 / 4.2 | 174 / 11 | 641 / 59 | 127 / 3.9 | 155 / 4.4 | 149 / 2.2 | 179 / 0.4 |
| [Sereja and Intervals](combinatorics/with-dp/sereja-and-intervals/main.tz) | [367/E](https://codeforces.com/problemset/problem/367/E) | 2700 | combinatorics, dp | 45 | 23 / 5.6 | 41 / 5.4 | 26 / 6.2 | 253 / 184 | 22 / 4.2 | 26 / 5.9 | 28 / 3.4 | 24 / 1.8 |
| [Chips on a Line](combinatorics/with-dp/chips-on-a-line/main.tz) | [1997/F](https://codeforces.com/problemset/problem/1997/F) | 2700 | brute force, combinatorics, dp, greedy, math | 20 | 323 / 9.2 | 224 / 7.9 | 269 / 11 | 476 / 64 | 228 / 8.0 | 319 / 8.0 | 225 / 6.1 | 260 / 4.5 |
| [Minibuses on Venus (hard version)](combinatorics/with-dp/minibuses-on-venus-hard-version/main.tz) | [1808/E3](https://codeforces.com/problemset/problem/1808/E3) | 2800 | brute force, combinatorics, dp, math | 95 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [PalindORme](combinatorics/with-dp/palindorme/main.tz) | [1605/F](https://codeforces.com/problemset/problem/1605/F) | 2900 | combinatorics, dp | 80 | 108 / 4.4 | 78 / 4.3 | 79 / 5.9 | 753 / 57 | 78 / 4.0 | 81 / 4.3 | 75 / 2.4 | 72 / 0.6 |
| [2-Coloring](combinatorics/with-dp/2-coloring/main.tz) | [1503/E](https://codeforces.com/problemset/problem/1503/E) | 3100 | combinatorics, dp, math | 50 | 110 / 4.3 | 99 / 4.2 | 99 / 5.7 | 1330 / 56 | 89 / 3.9 | 79 / 4.2 | 94 / 2.3 | 113 / 0.4 |
| [Koxia and Sequence](combinatorics/with-dp/koxia-and-sequence/main.tz) | [1770/F](https://codeforces.com/problemset/problem/1770/F) | 3100 | bitmasks, combinatorics, dp, math, number theory | 28 | 9 / 4.1 | 9 / 4.2 | 11 / 5.4 | 227 / 58 | 9 / 3.9 | 9 / 4.3 | 6 / 2.1 | 7 / 0.3 |
| [Unique Strings](combinatorics/with-dp/unique-strings/main.tz) | [1954/F](https://codeforces.com/problemset/problem/1954/F) | 3100 | combinatorics, dp, math | 86 | 25 / 4.4 | 25 / 4.2 | 24 / 5.8 | 243 / 57 | 24 / 3.9 | 20 / 4.2 | 24 / 2.3 | 24 / 0.5 |
| [A Perfect Problem](combinatorics/with-dp/a-perfect-problem/main.tz) | [1603/E](https://codeforces.com/problemset/problem/1603/E) | 3200 | combinatorics, dp, math | 52 | 217 / 4.7 | 123 / 4.7 | 138 / 11 | 1206 / 76 | 124 / 4.1 | 149 / 4.8 | 119 / 2.4 | 169 / 3.1 |
| [Nora's Toy Boxes](combinatorics/with-dp/noras-toy-boxes/main.tz) | [1292/F](https://codeforces.com/problemset/problem/1292/F) | 3500 | bitmasks, combinatorics, dp | 50 | 4 / 4.5 | 4 / 4.5 | 5 / 6.2 | 36 / 58 | 4 / 4.0 | 4 / 4.4 | 1 / 2.6 | 1 / 0.7 |

### Combinatorics: polynomials and probability

Folder `combinatorics/polynomials-and-probability`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Die Roll](combinatorics/polynomials-and-probability/die-roll/main.tz) | [9/A](https://codeforces.com/problemset/problem/9/A) | 800 | math, probabilities | 36 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bubble Strike](combinatorics/polynomials-and-probability/bubble-strike/main.tz) | [1599/C](https://codeforces.com/problemset/problem/1599/C) | 2000 | combinatorics, math, probabilities, ternary search | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [New Year and Arbitrary Arrangement](combinatorics/polynomials-and-probability/new-year-and-arbitrary-arrangement/main.tz) | [908/D](https://codeforces.com/problemset/problem/908/D) | 2200 | dp, math, probabilities | 24 | 6 / 12 | 7 / 12 | 8 / 15 | 47 / 72 | 7 / 12 | 5 / 4.2 | 3 / 9.7 | 3 / 10 |
| [Makoto and a Blackboard](combinatorics/polynomials-and-probability/makoto-and-a-blackboard/main.tz) | [1097/D](https://codeforces.com/problemset/problem/1097/D) | 2200 | dp, math, number theory, probabilities | 44 | 44 / 4.1 | 45 / 4.2 | 46 / 5.5 | 272 / 57 | 44 / 3.9 | 44 / 4.2 | 41 / 2.1 | 58 / 0.4 |
| [Card Game](combinatorics/polynomials-and-probability/card-game-2025-e/main.tz) | [2025/E](https://codeforces.com/problemset/problem/2025/E) | 2200 | combinatorics, dp, fft, greedy, math | 51 | 132 / 4.1 | 130 / 4.2 | 144 / 10 | 799 / 57 | 131 / 3.9 | 128 / 4.2 | 123 / 2.2 | 132 / 0.3 |
| [DZY Loves FFT](combinatorics/polynomials-and-probability/dzy-loves-fft/main.tz) | [444/B](https://codeforces.com/problemset/problem/444/B) | 2300 | probabilities | 8 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [ZS and The Birthday Paradox](combinatorics/polynomials-and-probability/zs-and-the-birthday-paradox/main.tz) | [711/E](https://codeforces.com/problemset/problem/711/E) | 2300 | math, number theory, probabilities | 139 | 6 / 4.1 | 6 / 4.2 | 7 / 5.5 | 45 / 57 | 6 / 3.9 | 6 / 4.2 | 3 / 2.1 | 3 / 0.4 |
| [Barrels and boxes](combinatorics/polynomials-and-probability/barrels-and-boxes/main.tz) | [768/F](https://codeforces.com/problemset/problem/768/F) | 2300 | brute force, combinatorics, math, number theory, probabilities | 72 | 6 / 8.4 | 6 / 7.3 | 8 / 14 | 45 / 66 | 5 / 6.5 | 5 / 6.8 | 2 / 5.1 | 2 / 3.6 |
| [Steps to One](combinatorics/polynomials-and-probability/steps-to-one/main.tz) | [1139/D](https://codeforces.com/problemset/problem/1139/D) | 2300 | dp, math, number theory, probabilities | 109 | 9 / 4.9 | 9 / 4.7 | 9 / 6.2 | 91 / 61 | 8 / 4.4 | 8 / 4.7 | 8 / 2.7 | 6 / 1.0 |
| [Sonya and Informatics](combinatorics/polynomials-and-probability/sonya-and-informatics/main.tz) | [1151/F](https://codeforces.com/problemset/problem/1151/F) | 2300 | combinatorics, dp, matrices, probabilities | 77 | 9 / 4.2 | 7 / 4.2 | 9 / 6.4 | 108 / 57 | 8 / 3.9 | 9 / 4.3 | 4 / 2.2 | 5 / 0.4 |
| [Nauuo and Pictures (easy version)](combinatorics/polynomials-and-probability/nauuo-and-pictures-easy-version/main.tz) | [1172/C1](https://codeforces.com/problemset/problem/1172/C1) | 2300 | dp, probabilities | 75 | 4 / 4.1 | 4 / 4.2 | 5 / 5.6 | 32 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Placing Rooks](combinatorics/polynomials-and-probability/placing-rooks/main.tz) | [1342/E](https://codeforces.com/problemset/problem/1342/E) | 2300 | combinatorics, fft, math | 34 | 13 / 8.4 | 13 / 7.2 | 17 / 15 | 145 / 69 | 12 / 6.5 | 11 / 6.8 | 13 / 5.2 | 12 / 3.6 |
| [Robot Cleaner Revisit](combinatorics/polynomials-and-probability/robot-cleaner-revisit/main.tz) | [1623/D](https://codeforces.com/problemset/problem/1623/D) | 2300 | implementation, math, probabilities | 78 | 7 / 4.1 | 7 / 4.2 | 8 / 5.5 | 47 / 58 | 6 / 3.9 | 7 / 4.3 | 4 / 2.2 | 4 / 0.4 |
| [Abnormal Permutation Pairs (easy version)](combinatorics/polynomials-and-probability/abnormal-permutation-pairs-easy-version/main.tz) | [1542/E1](https://codeforces.com/problemset/problem/1542/E1) | 2400 | combinatorics, dp, fft, math | 56 | 5 / 4.2 | 5 / 4.2 | 6 / 6.4 | 35 / 58 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Top Scorer](combinatorics/polynomials-and-probability/the-top-scorer/main.tz) | [1096/E](https://codeforces.com/problemset/problem/1096/E) | 2500 | combinatorics, dp, math, probabilities | 23 | 9 / 4.3 | 8 / 4.2 | 9 / 5.7 | 86 / 57 | 8 / 3.9 | 8 / 4.2 | 6 / 2.3 | 6 / 0.4 |
| [Function Sum](combinatorics/polynomials-and-probability/function-sum/main.tz) | [1731/F](https://codeforces.com/problemset/problem/1731/F) | 2500 | brute force, combinatorics, dp, fft, math | 93 | 4 / 4.1 | 4 / 4.2 | 6 / 6.7 | 41 / 58 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Serval and Bonus Problem](combinatorics/polynomials-and-probability/serval-and-bonus-problem/main.tz) | [1153/F](https://codeforces.com/problemset/problem/1153/F) | 2600 | combinatorics, dp, math, probabilities | 60 | 22 / 4.3 | 10 / 4.2 | 10 / 5.7 | 104 / 57 | 10 / 3.9 | 10 / 4.2 | 8 / 2.2 | 8 / 0.4 |
| [Crypto Lights](combinatorics/polynomials-and-probability/crypto-lights/main.tz) | [1523/E](https://codeforces.com/problemset/problem/1523/E) | 2600 | combinatorics, dp, math, probabilities | 57 | 34 / 6.1 | 31 / 6.0 | 32 / 11 | 324 / 61 | 30 / 4.9 | 27 / 5.3 | 38 / 3.7 | 28 / 2.1 |
| [Card Guessing](combinatorics/polynomials-and-probability/card-guessing/main.tz) | [1765/C](https://codeforces.com/problemset/problem/1765/C) | 2600 | combinatorics, dp, probabilities | 60 | 162 / 4.2 | 148 / 4.2 | 170 / 11 | 2255 / 59 | 161 / 3.9 | 147 / 4.2 | 146 / 2.3 | 177 / 2.7 |
| [Timber](combinatorics/polynomials-and-probability/timber/main.tz) | [1821/F](https://codeforces.com/problemset/problem/1821/F) | 2600 | combinatorics, dp, fft, math | 99 | 12 / 13 | 12 / 11 | 18 / 21 | 108 / 80 | 11 / 9.5 | 11 / 9.8 | 9 / 8.2 | 9 / 8.1 |
| [String Counting](combinatorics/polynomials-and-probability/string-counting/main.tz) | [1487/G](https://codeforces.com/problemset/problem/1487/G) | 2700 | combinatorics, dp, fft, math | 15 | 1054 / 11 | 466 / 9.7 | 288 / 100 | 2264 / 311 | 463 / 9.4 | 401 / 9.4 | 175 / 8.2 | 201 / 6.3 |
| [Abnormal Permutation Pairs (hard version)](combinatorics/polynomials-and-probability/abnormal-permutation-pairs-hard-version/main.tz) | [1542/E2](https://codeforces.com/problemset/problem/1542/E2) | 2700 | combinatorics, dp, fft, math | 84 | 623 / 9.4 | 343 / 9.4 | 351 / 20 | 777 / 207 | 549 / 9.1 | 507 / 9.4 | 256 / 7.7 | 342 / 6.0 |
| [Bandit Blues](combinatorics/polynomials-and-probability/bandit-blues/main.tz) | [960/G](https://codeforces.com/problemset/problem/960/G) | 2900 | combinatorics, dp, fft, math | 74 | 509 / 17 | 128 / 14 | 146 / 25 | 846 / 83 | 233 / 15 | 512 / 14 | 114 / 15 | 262 / 13 |
| [Basis](combinatorics/polynomials-and-probability/basis/main.tz) | [1644/F](https://codeforces.com/problemset/problem/1644/F) | 2900 | combinatorics, fft, math, number theory | 17 | 52 / 8.8 | 66 / 13 | 61 / 15 | 719 / 80 | 45 / 10 | 43 / 9.4 | 95 / 9.6 | 63 / 8.4 |
| [ZS Shuffles Cards](combinatorics/polynomials-and-probability/zs-shuffles-cards/main.tz) | [1392/H](https://codeforces.com/problemset/problem/1392/H) | 3000 | combinatorics, dp, math, probabilities | 25 | 20 / 27 | 16 / 21 | 27 / 44 | 77 / 96 | 21 / 29 | 15 / 21 | 8 / 17 | 7 / 16 |
| [Centroid Probabilities](combinatorics/polynomials-and-probability/centroid-probabilities/main.tz) | [1667/E](https://codeforces.com/problemset/problem/1667/E) | 3000 | combinatorics, dp, fft, math | 15 | 4 / 4.3 | 4 / 4.2 | 5 / 5.7 | 34 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.3 | 1 / 0.6 |
| [Marek and Matching (easy version)](combinatorics/polynomials-and-probability/marek-and-matching-easy-version/main.tz) | [1210/F1](https://codeforces.com/problemset/problem/1210/F1) | 3100 | brute force, probabilities | 28 | 13 / 4.3 | 8 / 4.3 | 12 / 5.7 | 246 / 60 | 10 / 3.9 | 9 / 4.2 | 6 / 2.2 | 5 / 0.5 |
| [Slime and Sequences (Easy Version)](combinatorics/polynomials-and-probability/slime-and-sequences-easy-version/main.tz) | [1349/F1](https://codeforces.com/problemset/problem/1349/F1) | 3100 | dp, fft, math | 22 | 13 / 4.9 | 6 / 4.6 | 7 / 7.2 | 56 / 59 | 8 / 3.9 | 13 / 4.3 | 3 / 2.6 | 6 / 1.0 |
| [INOI Final Contests](combinatorics/polynomials-and-probability/inoi-final-contests/main.tz) | [1439/D](https://codeforces.com/problemset/problem/1439/D) | 3100 | combinatorics, dp, fft | 28 | 53 / 4.3 | 37 / 4.3 | 38 / 6.6 | 268 / 58 | 36 / 4.0 | 37 / 4.3 | 33 / 2.3 | 29 / 0.5 |
| [PolandBall and Many Other Balls](combinatorics/polynomials-and-probability/polandball-and-many-other-balls/main.tz) | [755/G](https://codeforces.com/problemset/problem/755/G) | 3200 | combinatorics, divide and conquer, dp, fft, math, number theory | 10 | 6 / 4.4 | 5 / 4.3 | 5 / 6.1 | 43 / 58 | 5 / 3.9 | 5 / 4.3 | 2 / 2.3 | 2 / 0.5 |
| [Mergesort Strikes Back](combinatorics/polynomials-and-probability/mergesort-strikes-back/main.tz) | [1081/G](https://codeforces.com/problemset/problem/1081/G) | 3200 | math, probabilities | 128 | 6 / 8.8 | 6 / 7.9 | 8 / 14 | 41 / 70 | 6 / 8.0 | 5 / 7.9 | 2 / 5.2 | 2 / 3.9 |
| [Marek and Matching (hard version)](combinatorics/polynomials-and-probability/marek-and-matching-hard-version/main.tz) | [1210/F2](https://codeforces.com/problemset/problem/1210/F2) | 3200 | brute force, probabilities | 27 | 92 / 7.2 | 121 / 6.5 | 185 / 13 | 680 / 69 | 127 / 7.4 | 80 / 7.7 | 108 / 4.3 | 71 / 2.4 |
| [Game of AI (easy version)](combinatorics/polynomials-and-probability/game-of-ai-easy-version/main.tz) | [1704/H1](https://codeforces.com/problemset/problem/1704/H1) | 3200 | combinatorics, constructive algorithms, dp, fft, math | 20 | 84 / 4.4 | 83 / 4.2 | 78 / 6.0 | 653 / 57 | 81 / 3.9 | 85 / 4.3 | 82 / 2.3 | 74 / 0.6 |
| [Transforming Sequence](combinatorics/polynomials-and-probability/transforming-sequence/main.tz) | [623/E](https://codeforces.com/problemset/problem/623/E) | 3300 | combinatorics, dp, fft, math | 154 | 721 / 8.5 | 672 / 7.6 | 709 / 14 | 1491 / 93 | 677 / 7.0 | 692 / 7.0 | 649 / 5.9 | 636 / 5.0 |
| [AmShZ Farm](combinatorics/polynomials-and-probability/amshz-farm/main.tz) | [1528/F](https://codeforces.com/problemset/problem/1528/F) | 3300 | combinatorics, fft, math | 21 | 89 / 18 | 36 / 16 | 42 / 21 | 357 / 79 | 45 / 16 | 59 / 14 | 39 / 13 | 51 / 12 |
| [Problems for Codeforces](combinatorics/polynomials-and-probability/problems-for-codeforces/main.tz) | [1580/F](https://codeforces.com/problemset/problem/1580/F) | 3300 | combinatorics, fft, math | 45 | 83 / 12 | 23 / 10 | 28 / 15 | 192 / 75 | 37 / 9.7 | 82 / 9.7 | 21 / 7.7 | 44 / 7.5 |
| [Don't Exceed](combinatorics/polynomials-and-probability/dont-exceed/main.tz) | [913/H](https://codeforces.com/problemset/problem/913/H) | 3400 | math, probabilities | 120 | 7 / 5.4 | 10 / 4.9 | 13 / 11 | 126 / 101 | 15 / 4.4 | 12 / 5.3 | 3 / 2.8 | 3 / 2.0 |
| [Slime and Sequences (Hard Version)](combinatorics/polynomials-and-probability/slime-and-sequences-hard-version/main.tz) | [1349/F2](https://codeforces.com/problemset/problem/1349/F2) | 3500 | dp, fft, math | 22 | 13 / 4.9 | 6 / 4.6 | 7 / 7.3 | 52 / 60 | 8 / 3.9 | 13 / 4.3 | 3 / 2.6 | 6 / 1.0 |
| [Nezzar and Chocolate Bars](combinatorics/polynomials-and-probability/nezzar-and-chocolate-bars/main.tz) | [1477/F](https://codeforces.com/problemset/problem/1477/F) | 3500 | combinatorics, fft, math, probabilities | 173 | 141 / 5.8 | 104 / 5.7 | 124 / 11 | 1713 / 149 | 100 / 5.2 | 116 / 6.1 | 102 / 3.5 | 134 / 2.4 |
| [Three Minimums](combinatorics/polynomials-and-probability/three-minimums/main.tz) | [1654/H](https://codeforces.com/problemset/problem/1654/H) | 3500 | combinatorics, constructive algorithms, divide and conquer, dp, fft, math | 25 | 1551 / 203 | 428 / 196 | 496 / 307 | 3469 / 417 | 701 / 198 | 1482 / 195 | 436 / 198 | 873 / 202 |
| [Koishi's Unconscious Permutation](combinatorics/polynomials-and-probability/koishis-unconscious-permutation/main.tz) | [1687/F](https://codeforces.com/problemset/problem/1687/F) | 3500 | fft, math | 38 | 9 / 4.7 | 6 / 4.6 | 7 / 8.0 | 51 / 60 | 6 / 4.0 | 9 / 4.3 | 2 / 2.4 | 4 / 0.9 |
| [Game of AI (hard version)](combinatorics/polynomials-and-probability/game-of-ai-hard-version/main.tz) | [1704/H2](https://codeforces.com/problemset/problem/1704/H2) | 3500 | combinatorics, fft, math | 3 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 32 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |

### Greedy: choice

Folder `greedy/choice`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Anton and Digits](greedy/choice/anton-and-digits/main.tz) | [734/B](https://codeforces.com/problemset/problem/734/B) | 800 | brute force, greedy, implementation, math | 60 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Declined Finalists](greedy/choice/declined-finalists/main.tz) | [859/A](https://codeforces.com/problemset/problem/859/A) | 800 | greedy, implementation | 25 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Friends Meeting](greedy/choice/friends-meeting/main.tz) | [931/A](https://codeforces.com/problemset/problem/931/A) | 800 | brute force, greedy, implementation, math | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Partition](greedy/choice/partition/main.tz) | [946/A](https://codeforces.com/problemset/problem/946/A) | 800 | greedy | 72 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Hit the Lottery](greedy/choice/hit-the-lottery/main.tz) | [996/A](https://codeforces.com/problemset/problem/996/A) | 800 | dp, greedy | 49 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Coins](greedy/choice/coins/main.tz) | [1061/A](https://codeforces.com/problemset/problem/1061/A) | 800 | greedy, implementation, math | 55 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Got Any Grapes?](greedy/choice/got-any-grapes/main.tz) | [1114/A](https://codeforces.com/problemset/problem/1114/A) | 800 | brute force, greedy, implementation | 94 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Another One Bites The Dust](greedy/choice/another-one-bites-the-dust/main.tz) | [1148/A](https://codeforces.com/problemset/problem/1148/A) | 800 | greedy | 57 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Stock Arbitraging](greedy/choice/stock-arbitraging/main.tz) | [1150/A](https://codeforces.com/problemset/problem/1150/A) | 800 | greedy, implementation | 124 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Nauuo and Votes](greedy/choice/nauuo-and-votes/main.tz) | [1173/A](https://codeforces.com/problemset/problem/1173/A) | 800 | greedy | 114 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Suits](greedy/choice/suits/main.tz) | [1271/A](https://codeforces.com/problemset/problem/1271/A) | 800 | brute force, greedy, math | 61 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Magic Numbers](greedy/choice/magic-numbers/main.tz) | [320/A](https://codeforces.com/problemset/problem/320/A) | 900 | brute force, greedy | 47 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Devu, the Singer and Churu, the Joker](greedy/choice/devu-the-singer-and-churu-the-joker/main.tz) | [439/A](https://codeforces.com/problemset/problem/439/A) | 900 | greedy, implementation | 26 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Holidays](greedy/choice/holidays/main.tz) | [670/A](https://codeforces.com/problemset/problem/670/A) | 900 | brute force, constructive algorithms, greedy, math | 198 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sasha and His Trip](greedy/choice/sasha-and-his-trip/main.tz) | [1113/A](https://codeforces.com/problemset/problem/1113/A) | 900 | dp, greedy, math | 26 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Eating Soup](greedy/choice/eating-soup/main.tz) | [1163/A](https://codeforces.com/problemset/problem/1163/A) | 900 | greedy, math | 54 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Contest for Robots](greedy/choice/contest-for-robots/main.tz) | [1321/A](https://codeforces.com/problemset/problem/1321/A) | 900 | greedy | 29 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Unique Number](greedy/choice/unique-number/main.tz) | [1462/C](https://codeforces.com/problemset/problem/1462/C) | 900 | brute force, greedy, math | 23 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Cableway](greedy/choice/cableway/main.tz) | [90/A](https://codeforces.com/problemset/problem/90/A) | 1000 | greedy, math | 55 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [K-Periodic Array](greedy/choice/k-periodic-array/main.tz) | [371/A](https://codeforces.com/problemset/problem/371/A) | 1000 | greedy, implementation, math | 24 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Bear and Raspberry](greedy/choice/bear-and-raspberry/main.tz) | [385/A](https://codeforces.com/problemset/problem/385/A) | 1000 | brute force, greedy, implementation | 32 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Find Amir](greedy/choice/find-amir/main.tz) | [804/A](https://codeforces.com/problemset/problem/804/A) | 1000 | constructive algorithms, greedy, math | 31 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Mahmoud and Ehab and the MEX](greedy/choice/mahmoud-and-ehab-and-the-mex/main.tz) | [862/A](https://codeforces.com/problemset/problem/862/A) | 1000 | greedy, implementation | 39 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Buggy Robot](greedy/choice/buggy-robot/main.tz) | [888/B](https://codeforces.com/problemset/problem/888/B) | 1000 | greedy | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Palindrome Dance](greedy/choice/palindrome-dance/main.tz) | [1040/A](https://codeforces.com/problemset/problem/1040/A) | 1000 | greedy | 53 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Disturbed People](greedy/choice/disturbed-people/main.tz) | [1077/B](https://codeforces.com/problemset/problem/1077/B) | 1000 | greedy | 38 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Chunga-Changa](greedy/choice/chunga-changa/main.tz) | [1181/A](https://codeforces.com/problemset/problem/1181/A) | 1000 | greedy, math | 39 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Little Pigs and Wolves](greedy/choice/little-pigs-and-wolves/main.tz) | [116/B](https://codeforces.com/problemset/problem/116/B) | 1100 | greedy, implementation | 76 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Vasya and the Bus](greedy/choice/vasya-and-the-bus/main.tz) | [190/A](https://codeforces.com/problemset/problem/190/A) | 1100 | greedy, math | 54 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Nuts](greedy/choice/nuts/main.tz) | [402/A](https://codeforces.com/problemset/problem/402/A) | 1100 | greedy, math | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Ilya and Diplomas](greedy/choice/ilya-and-diplomas/main.tz) | [557/A](https://codeforces.com/problemset/problem/557/A) | 1100 | greedy, implementation, math | 56 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Joysticks](greedy/choice/joysticks/main.tz) | [651/A](https://codeforces.com/problemset/problem/651/A) | 1100 | dp, greedy, implementation, math | 39 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Weird Rounding](greedy/choice/weird-rounding/main.tz) | [779/B](https://codeforces.com/problemset/problem/779/B) | 1100 | brute force, greedy | 161 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Quadcopter Competition](greedy/choice/quadcopter-competition/main.tz) | [883/M](https://codeforces.com/problemset/problem/883/M) | 1100 | greedy, math | 100 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Maximum Sum of Digits](greedy/choice/maximum-sum-of-digits/main.tz) | [1060/B](https://codeforces.com/problemset/problem/1060/B) | 1100 | greedy | 68 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Regular Bracket Sequence](greedy/choice/regular-bracket-sequence/main.tz) | [1132/A](https://codeforces.com/problemset/problem/1132/A) | 1100 | greedy, implementation | 173 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bus Game](greedy/choice/bus-game/main.tz) | [79/A](https://codeforces.com/problemset/problem/79/A) | 1200 | greedy | 99 | 4 / 4.1 | 3 / 4.2 | 6 / 7.7 | 30 / 57 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Chewbaсca and Number](greedy/choice/chewbaca-and-number/main.tz) | [514/A](https://codeforces.com/problemset/problem/514/A) | 1200 | greedy, implementation | 43 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Bear and Elections](greedy/choice/bear-and-elections/main.tz) | [574/A](https://codeforces.com/problemset/problem/574/A) | 1200 | greedy, implementation | 35 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Mischievous Mess Makers](greedy/choice/mischievous-mess-makers/main.tz) | [645/B](https://codeforces.com/problemset/problem/645/B) | 1200 | greedy, math | 92 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Maximum Number](greedy/choice/maximum-number/main.tz) | [774/C](https://codeforces.com/problemset/problem/774/C) | 1200 | *special, constructive algorithms, greedy, implementation | 13 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Coins](greedy/choice/coins-58-b/main.tz) | [58/B](https://codeforces.com/problemset/problem/58/B) | 1300 | greedy | 50 | 4 / 4.1 | 5 / 4.2 | 6 / 5.4 | 28 / 55 | 4 / 3.9 | 5 / 4.2 | 2 / 2.1 | 2 / 0.3 |
| [A Student's Dream](greedy/choice/a-students-dream/main.tz) | [62/A](https://codeforces.com/problemset/problem/62/A) | 1300 | greedy, math | 60 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [A and B and Team Training](greedy/choice/team-training/program.tz) | [519/C](https://codeforces.com/problemset/problem/519/C) | 1300 | greedy | 52 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 35 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Packets](greedy/choice/packets/main.tz) | [1037/A](https://codeforces.com/problemset/problem/1037/A) | 1300 | constructive algorithms, greedy, math | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [A Prank](greedy/choice/a-prank/main.tz) | [1062/A](https://codeforces.com/problemset/problem/1062/A) | 1300 | greedy, implementation | 99 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Given Length and Sum of Digits...](greedy/choice/given-length-and-sum-of-digits/main.tz) | [489/C](https://codeforces.com/problemset/problem/489/C) | 1400 | dp, greedy, implementation | 65 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Our Tanya is Crying Out Loud](greedy/choice/our-tanya-is-crying-out-loud/main.tz) | [940/B](https://codeforces.com/problemset/problem/940/B) | 1400 | dp, greedy | 58 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Sheldon and Ice Pieces](greedy/choice/sheldon-and-ice-pieces/main.tz) | [328/B](https://codeforces.com/problemset/problem/328/B) | 1500 | greedy | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Bus](greedy/choice/bus/main.tz) | [864/C](https://codeforces.com/problemset/problem/864/C) | 1500 | greedy, implementation, math | 72 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Hobbits' Party](greedy/choice/hobbits-party/main.tz) | [125/C](https://codeforces.com/problemset/problem/125/C) | 1600 | constructive algorithms, greedy | 28 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Secrets](greedy/choice/secrets/main.tz) | [333/A](https://codeforces.com/problemset/problem/333/A) | 1600 | greedy | 28 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Luba And The Ticket](greedy/choice/luba-and-the-ticket/main.tz) | [845/B](https://codeforces.com/problemset/problem/845/B) | 1600 | brute force, greedy, implementation | 145 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 56 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Door Frames](greedy/choice/door-frames/main.tz) | [910/B](https://codeforces.com/problemset/problem/910/B) | 1600 | greedy, implementation | 120 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Party Lemonade](greedy/choice/party-lemonade/main.tz) | [913/C](https://codeforces.com/problemset/problem/913/C) | 1600 | bitmasks, dp, greedy | 86 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Remove the Substring (easy version)](greedy/choice/remove-the-substring-easy-version/main.tz) | [1203/D1](https://codeforces.com/problemset/problem/1203/D1) | 1600 | greedy, implementation | 44 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Jzzhu and Chocolate](greedy/choice/jzzhu-and-chocolate/main.tz) | [449/A](https://codeforces.com/problemset/problem/449/A) | 1700 | greedy, math | 92 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Permute Digits](greedy/choice/permute-digits/main.tz) | [915/C](https://codeforces.com/problemset/problem/915/C) | 1700 | dp, greedy | 157 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Help General](greedy/choice/help-general/main.tz) | [142/B](https://codeforces.com/problemset/problem/142/B) | 1800 | constructive algorithms, greedy, implementation | 103 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Table Decorations](greedy/choice/table-decorations/main.tz) | [478/C](https://codeforces.com/problemset/problem/478/C) | 1800 | greedy | 42 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 2.2 |
| [String Coloring (easy version)](greedy/choice/string-coloring/program.tz) | [1296/E1](https://codeforces.com/problemset/problem/1296/E1) | 1800 | dp | 48 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Rock, Paper, Scissors](greedy/choice/rock-paper-scissors-1426-e/main.tz) | [1426/E](https://codeforces.com/problemset/problem/1426/E) | 1800 | brute force, constructive algorithms, flows, greedy, math | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Washer, Dryer, Folder](greedy/choice/washer-dryer-folder/main.tz) | [452/D](https://codeforces.com/problemset/problem/452/D) | 1900 | greedy, implementation | 34 | 4 / 4.3 | 4 / 4.2 | 4 / 5.5 | 29 / 56 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Game of the Rows](greedy/choice/game-of-the-rows/main.tz) | [839/B](https://codeforces.com/problemset/problem/839/B) | 1900 | brute force, greedy, implementation | 78 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Inna and Pink Pony](greedy/choice/inna-and-pink-pony/main.tz) | [374/A](https://codeforces.com/problemset/problem/374/A) | 2000 | greedy, implementation | 47 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Om Nom and Candies](greedy/choice/om-nom-and-candies/main.tz) | [526/C](https://codeforces.com/problemset/problem/526/C) | 2000 | brute force, greedy, math | 75 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 35 / 58 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Jamie and Binary Sequence (changed after round)](greedy/choice/jamie-and-binary-sequence-changed-after-round/main.tz) | [916/B](https://codeforces.com/problemset/problem/916/B) | 2000 | bitmasks, greedy, math | 133 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Divisibility by 25](greedy/choice/divisibility-by-25/main.tz) | [988/E](https://codeforces.com/problemset/problem/988/E) | 2100 | brute force, greedy | 52 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Square Tiling](greedy/choice/square-tiling/main.tz) | [432/E](https://codeforces.com/problemset/problem/432/E) | 2300 | constructive algorithms, greedy | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Goats and Wolves](greedy/choice/goats-and-wolves/main.tz) | [45/F](https://codeforces.com/problemset/problem/45/F) | 2500 | greedy | 104 | 16 / 23 | 13 / 22 | 20 / 37 | 66 / 97 | 12 / 21 | 17 / 22 | 10 / 16 | 8 / 17 |

### Greedy: sorting

Folder `greedy/sorting`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [The New Year: Meeting Friends](greedy/sorting/the-new-year-meeting-friends/main.tz) | [723/A](https://codeforces.com/problemset/problem/723/A) | 800 | implementation, math, sortings | 48 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Year of University Entrance](greedy/sorting/year-of-university-entrance/main.tz) | [769/A](https://codeforces.com/problemset/problem/769/A) | 800 | *special, implementation, sortings | 45 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Olympiad](greedy/sorting/olympiad/main.tz) | [937/A](https://codeforces.com/problemset/problem/937/A) | 800 | implementation, sortings | 21 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Teams Forming](greedy/sorting/teams-forming/main.tz) | [1092/B](https://codeforces.com/problemset/problem/1092/B) | 800 | sortings | 16 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Paint the Numbers](greedy/sorting/paint-the-numbers/main.tz) | [1209/A](https://codeforces.com/problemset/problem/1209/A) | 800 | greedy, implementation, math | 21 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Destroyer](greedy/sorting/destroyer/main.tz) | [1836/A](https://codeforces.com/problemset/problem/1836/A) | 800 | implementation, sortings | 22 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Burglar and Matches](greedy/sorting/burglar-and-matches/main.tz) | [16/B](https://codeforces.com/problemset/problem/16/B) | 900 | greedy, implementation, sortings | 49 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sale](greedy/sorting/sale/main.tz) | [34/B](https://codeforces.com/problemset/problem/34/B) | 900 | greedy, sortings | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Business trip](greedy/sorting/business-trip/main.tz) | [149/A](https://codeforces.com/problemset/problem/149/A) | 900 | greedy, implementation, sortings | 39 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Twins](greedy/sorting/twins/main.tz) | [160/A](https://codeforces.com/problemset/problem/160/A) | 900 | greedy, sortings | 29 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Puzzles](greedy/sorting/puzzles/main.tz) | [337/A](https://codeforces.com/problemset/problem/337/A) | 900 | greedy | 18 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Gravity Flip](greedy/sorting/gravity-flip/main.tz) | [405/A](https://codeforces.com/problemset/problem/405/A) | 900 | greedy, implementation, sortings | 32 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Bear and Three Balls](greedy/sorting/bear-and-three-balls/main.tz) | [653/A](https://codeforces.com/problemset/problem/653/A) | 900 | brute force, implementation, sortings | 84 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Getting an A](greedy/sorting/getting-an-a/main.tz) | [991/B](https://codeforces.com/problemset/problem/991/B) | 900 | greedy, sortings | 61 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Stages](greedy/sorting/stages/main.tz) | [1011/A](https://codeforces.com/problemset/problem/1011/A) | 900 | greedy, implementation, sortings | 29 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Generate Login](greedy/sorting/generate-login/main.tz) | [909/A](https://codeforces.com/problemset/problem/909/A) | 1000 | brute force, greedy, sortings | 64 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Yellow Cards](greedy/sorting/yellow-cards/main.tz) | [1215/A](https://codeforces.com/problemset/problem/1215/A) | 1000 | greedy, implementation, math | 44 | 4 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Correct Solution?](greedy/sorting/correct-solution/main.tz) | [12/B](https://codeforces.com/problemset/problem/12/B) | 1100 | implementation, sortings | 32 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Unlucky Ticket](greedy/sorting/unlucky-ticket/main.tz) | [160/B](https://codeforces.com/problemset/problem/160/B) | 1100 | greedy, sortings | 55 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Sockets](greedy/sorting/sockets/main.tz) | [257/A](https://codeforces.com/problemset/problem/257/A) | 1100 | greedy, implementation, sortings | 34 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Making a String](greedy/sorting/making-a-string/main.tz) | [624/B](https://codeforces.com/problemset/problem/624/B) | 1100 | greedy, sortings | 57 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Points on the line](greedy/sorting/points-on-the-line/main.tz) | [940/A](https://codeforces.com/problemset/problem/940/A) | 1200 | brute force, greedy, sortings | 35 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Cutting](greedy/sorting/cutting/main.tz) | [998/B](https://codeforces.com/problemset/problem/998/B) | 1200 | dp, greedy, sortings | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Exam in BerSU (easy version)](greedy/sorting/exam-in-bersu-easy-version/main.tz) | [1185/C1](https://codeforces.com/problemset/problem/1185/C1) | 1200 | greedy, sortings | 39 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Difference Row](greedy/sorting/difference-row/main.tz) | [347/A](https://codeforces.com/problemset/problem/347/A) | 1300 | constructive algorithms, implementation, sortings | 16 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 26 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Eight Point Sets](greedy/sorting/eight-point-sets/main.tz) | [334/B](https://codeforces.com/problemset/problem/334/B) | 1400 | sortings | 45 | 4 / 4.1 | 4 / 4.4 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Fox and Box Accumulation](greedy/sorting/fox-and-box-accumulation/main.tz) | [388/A](https://codeforces.com/problemset/problem/388/A) | 1400 | greedy, sortings | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Pasha Maximizes](greedy/sorting/pasha-maximizes/main.tz) | [435/B](https://codeforces.com/problemset/problem/435/B) | 1400 | greedy | 46 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Drazil and Factorial](greedy/sorting/drazil-and-factorial/main.tz) | [515/C](https://codeforces.com/problemset/problem/515/C) | 1400 | greedy, math, sortings | 45 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Kayaking](greedy/sorting/kayaking/main.tz) | [863/B](https://codeforces.com/problemset/problem/863/B) | 1500 | brute force, greedy, sortings | 20 | 4 / 4.1 | 4 / 4.2 | 6 / 9.9 | 34 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [The Elder Trolls IV: Oblivon](greedy/sorting/the-elder-trolls-iv-oblivon/main.tz) | [73/A](https://codeforces.com/problemset/problem/73/A) | 1600 | greedy, math | 47 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Memory and De-Evolution](greedy/sorting/memory-and-de-evolution/main.tz) | [712/C](https://codeforces.com/problemset/problem/712/C) | 1600 | greedy, math | 76 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Petya's Exams](greedy/sorting/petyas-exams/main.tz) | [978/G](https://codeforces.com/problemset/problem/978/G) | 1700 | greedy, implementation, sortings | 77 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Coffee and Coursework (Easy version)](greedy/sorting/coffee-and-coursework-easy-version/main.tz) | [1118/D1](https://codeforces.com/problemset/problem/1118/D1) | 1700 | brute force, greedy | 26 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Heidi and Library (easy)](greedy/sorting/heidi-and-library-easy/main.tz) | [802/A](https://codeforces.com/problemset/problem/802/A) | 1800 | greedy | 27 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Math Show](greedy/sorting/math-show/main.tz) | [846/B](https://codeforces.com/problemset/problem/846/B) | 1800 | brute force, greedy | 84 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Berland Elections](greedy/sorting/berland-elections/main.tz) | [847/F](https://codeforces.com/problemset/problem/847/F) | 2100 | greedy, sortings | 114 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |

### Dynamic programming: plain

Folder `dynamic-programming/plain`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [QAQ](dynamic-programming/plain/qaq/main.tz) | [894/A](https://codeforces.com/problemset/problem/894/A) | 800 | brute force, dp | 43 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Flipping Game](dynamic-programming/plain/flipping-game/main.tz) | [327/A](https://codeforces.com/problemset/problem/327/A) | 1200 | brute force, dp, implementation | 21 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 34 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Another Permutation Problem](dynamic-programming/plain/another-permutation-problem/main.tz) | [1859/C](https://codeforces.com/problemset/problem/1859/C) | 1200 | brute force, dp, greedy, math | 15 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Cut Ribbon](dynamic-programming/plain/cut-ribbon/main.tz) | [189/A](https://codeforces.com/problemset/problem/189/A) | 1300 | brute force, dp | 58 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Covered Path](dynamic-programming/plain/covered-path/main.tz) | [534/B](https://codeforces.com/problemset/problem/534/B) | 1400 | dp, greedy, math | 64 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vacations](dynamic-programming/plain/vacations/main.tz) | [698/A](https://codeforces.com/problemset/problem/698/A) | 1400 | dp | 88 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Bridge Renovation](dynamic-programming/plain/bridge-renovation/main.tz) | [2038/L](https://codeforces.com/problemset/problem/2038/L) | 1400 | brute force, dp, greedy, math, two pointers | 27 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Elimination](dynamic-programming/plain/elimination/main.tz) | [417/A](https://codeforces.com/problemset/problem/417/A) | 1500 | dp, implementation, math | 48 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bishwock](dynamic-programming/plain/bishwock/main.tz) | [991/D](https://codeforces.com/problemset/problem/991/D) | 1500 | dp, greedy | 72 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Multicolored Marbles](dynamic-programming/plain/multicolored-marbles/main.tz) | [209/A](https://codeforces.com/problemset/problem/209/A) | 1600 | dp, math | 50 | 6 / 4.1 | 6 / 4.2 | 7 / 5.4 | 33 / 55 | 6 / 3.9 | 6 / 4.2 | 3 / 2.1 | 3 / 0.3 |
| [Phone Number](dynamic-programming/plain/phone-number/main.tz) | [44/H](https://codeforces.com/problemset/problem/44/H) | 1700 | dp | 27 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Buns](dynamic-programming/plain/buns/main.tz) | [106/C](https://codeforces.com/problemset/problem/106/C) | 1700 | dp | 55 | 6 / 4.1 | 5 / 4.2 | 5 / 5.4 | 33 / 55 | 4 / 3.9 | 5 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Caesar's Legions](dynamic-programming/plain/caesars-legions/main.tz) | [118/D](https://codeforces.com/problemset/problem/118/D) | 1700 | dp | 38 | 4 / 4.1 | 4 / 4.2 | 4 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Clear Symmetry](dynamic-programming/plain/clear-symmetry/main.tz) | [201/A](https://codeforces.com/problemset/problem/201/A) | 1700 | constructive algorithms, dp, math | 100 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 30 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Up the Strip (simplified version)](dynamic-programming/plain/up-the-strip-simplified-version/main.tz) | [1561/D1](https://codeforces.com/problemset/problem/1561/D1) | 1700 | brute force, data structures, dp, math, number theory | 20 | 7 / 5.2 | 7 / 5.2 | 8 / 7.0 | 41 / 59 | 6 / 4.9 | 7 / 5.2 | 4 / 3.5 | 4 / 1.8 |
| [Logo Turtle](dynamic-programming/plain/logo-turtle/main.tz) | [132/C](https://codeforces.com/problemset/problem/132/C) | 1800 | dp | 59 | 4 / 4.8 | 4 / 4.6 | 5 / 6.2 | 31 / 57 | 5 / 3.9 | 5 / 4.3 | 1 / 2.5 | 1 / 0.9 |
| [Garland](dynamic-programming/plain/garland/main.tz) | [1286/A](https://codeforces.com/problemset/problem/1286/A) | 1800 | dp, greedy, sortings | 64 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Divisible by Twenty-Five](dynamic-programming/plain/divisible-by-twenty-five/main.tz) | [1575/D](https://codeforces.com/problemset/problem/1575/D) | 1800 | brute force, dfs and similar, dp | 74 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Игра в Девятку I](dynamic-programming/plain/i/main.tz) | [1769/D1](https://codeforces.com/problemset/problem/1769/D1) | 1800 | *special, brute force, dp | 100 | 6 / 10 | 6 / 4.7 | 8 / 7.6 | 44 / 67 | 7 / 4.1 | 6 / 9.7 | 2 / 2.7 | 2 / 1.0 |
| [Camels](dynamic-programming/plain/camels/main.tz) | [14/E](https://codeforces.com/problemset/problem/14/E) | 1900 | dp | 40 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Koa and the Beach (Easy Version)](dynamic-programming/plain/koa-and-the-beach-easy-version/main.tz) | [1384/B1](https://codeforces.com/problemset/problem/1384/B1) | 1900 | brute force, dp, greedy | 31 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Up the Strip](dynamic-programming/plain/up-the-strip/main.tz) | [1558/B](https://codeforces.com/problemset/problem/1558/B) | 1900 | brute force, dp, math, number theory, two pointers | 33 | 103 / 34 | 99 / 34 | 101 / 37 | 251 / 117 | 76 / 34 | 80 / 34 | 146 / 32 | 198 / 31 |
| [Red-Green Towers](dynamic-programming/plain/red-green-towers/main.tz) | [478/D](https://codeforces.com/problemset/problem/478/D) | 2000 | dp | 32 | 79 / 5.7 | 123 / 5.2 | 136 / 7.0 | 338 / 56 | 111 / 4.9 | 117 / 5.2 | 146 / 3.5 | 127 / 1.8 |
| [Generate a String](dynamic-programming/plain/generate-a-string/main.tz) | [710/E](https://codeforces.com/problemset/problem/710/E) | 2000 | dfs and similar, dp | 31 | 55 / 121 | 48 / 133 | 65 / 236 | 107 / 286 | 53 / 127 | 42 / 133 | 17 / 79 | 15 / 77 |
| [Stepan's Series](dynamic-programming/plain/stepans-series/main.tz) | [774/J](https://codeforces.com/problemset/problem/774/J) | 2000 | *special, dp | 51 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Tanya and Colored Candies](dynamic-programming/plain/tanya-and-colored-candies/main.tz) | [1057/C](https://codeforces.com/problemset/problem/1057/C) | 2000 | *special, dp | 21 | 5 / 4.9 | 6 / 4.6 | 6 / 6.2 | 38 / 57 | 5 / 4.3 | 5 / 4.6 | 2 / 2.7 | 2 / 1.1 |
| [Clear the String](dynamic-programming/plain/clear-the-string/main.tz) | [1132/F](https://codeforces.com/problemset/problem/1132/F) | 2000 | dp | 67 | 64 / 5.6 | 21 / 5.8 | 35 / 7.5 | 73 / 58 | 16 / 5.6 | 21 / 5.9 | 13 / 3.8 | 28 / 2.3 |
| [Chip Move](dynamic-programming/plain/chip-move/main.tz) | [1716/D](https://codeforces.com/problemset/problem/1716/D) | 2000 | brute force, dp, math | 3 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [The Wall (hard)](dynamic-programming/plain/the-wall-hard/main.tz) | [690/D3](https://codeforces.com/problemset/problem/690/D3) | 2100 | dp | 27 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 53 / 59 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [The Unbearable Lightness of Weights](dynamic-programming/plain/the-unbearable-lightness-of-weights/main.tz) | [1032/E](https://codeforces.com/problemset/problem/1032/E) | 2100 | dp, math | 31 | 168 / 11 | 113 / 7.6 | 127 / 15 | 363 / 64 | 104 / 11 | 62 / 11 | 137 / 5.8 | 122 / 4.1 |
| [Free Market](dynamic-programming/plain/free-market/main.tz) | [364/B](https://codeforces.com/problemset/problem/364/B) | 2200 | dp, greedy | 44 | 145 / 23 | 12 / 8.3 | 252 / 34 | 164 / 82 | 243 / 24 | 12 / 4.3 | 6 / 5.7 | 6 / 5.7 |
| [The Maths Lecture](dynamic-programming/plain/the-maths-lecture/main.tz) | [507/D](https://codeforces.com/problemset/problem/507/D) | 2200 | dp, implementation | 79 | 6 / 4.1 | 6 / 4.2 | 7 / 6.3 | 46 / 58 | 6 / 3.9 | 5 / 4.2 | 3 / 2.2 | 2 / 0.4 |
| [Bear and Tower of Cubes](dynamic-programming/plain/bear-and-tower-of-cubes/main.tz) | [679/B](https://codeforces.com/problemset/problem/679/B) | 2200 | binary search, dp, greedy | 45 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.6 | 1 / 0.3 |
| [Balanced String](dynamic-programming/plain/balanced-string/main.tz) | [1860/D](https://codeforces.com/problemset/problem/1860/D) | 2200 | dp | 58 | 24 / 5.4 | 13 / 5.1 | 19 / 11 | 73 / 74 | 25 / 4.6 | 12 / 5.1 | 11 / 3.0 | 10 / 2.0 |
| [Wall Bars](dynamic-programming/plain/wall-bars/main.tz) | [268/D](https://codeforces.com/problemset/problem/268/D) | 2300 | dp | 18 | 89 / 5.1 | 39 / 4.6 | 130 / 11 | 576 / 163 | 56 / 4.6 | 145 / 4.9 | 38 / 2.9 | 53 / 1.2 |
| [PE Lesson](dynamic-programming/plain/pe-lesson/main.tz) | [316/D1](https://codeforces.com/problemset/problem/316/D1) | 2300 | brute force, dp | 15 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Dima and Figure](dynamic-programming/plain/dima-and-figure/main.tz) | [273/D](https://codeforces.com/problemset/problem/273/D) | 2400 | dp | 44 | 64 / 5.3 | 52 / 5.5 | 60 / 12 | 348 / 121 | 58 / 5.1 | 72 / 5.7 | 41 / 3.6 | 35 / 2.0 |
| [Kuro and Topological Parity](dynamic-programming/plain/kuro-and-topological-parity/main.tz) | [979/E](https://codeforces.com/problemset/problem/979/E) | 2400 | dp | 89 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Tickets](dynamic-programming/plain/lucky-tickets/main.tz) | [1096/G](https://codeforces.com/problemset/problem/1096/G) | 2400 | divide and conquer, dp, fft | 114 | 29 / 19 | 26 / 19 | 36 / 39 | 205 / 101 | 28 / 21 | 27 / 19 | 19 / 17 | 22 / 16 |
| [FTL](dynamic-programming/plain/ftl/main.tz) | [1743/E](https://codeforces.com/problemset/problem/1743/E) | 2400 | binary search, dp | 70 | 24 / 4.1 | 22 / 4.2 | 25 / 5.5 | 76 / 58 | 23 / 3.9 | 30 / 4.3 | 20 / 2.2 | 30 / 0.4 |
| [Balance](dynamic-programming/plain/balance/main.tz) | [17/C](https://codeforces.com/problemset/problem/17/C) | 2500 | dp | 42 | 77 / 9.6 | 64 / 11 | 65 / 22 | 164 / 126 | 93 / 13 | 53 / 10 | 49 / 8.5 | 45 / 7.9 |
| [Sereja and Sets](dynamic-programming/plain/sereja-and-sets/main.tz) | [425/E](https://codeforces.com/problemset/problem/425/E) | 2500 | dp | 29 | 356 / 6.9 | 148 / 6.7 | 152 / 12 | 1389 / 68 | 151 / 8.3 | 148 / 6.8 | 150 / 3.9 | 150 / 2.5 |
| [Bear and Company](dynamic-programming/plain/bear-and-company/main.tz) | [771/D](https://codeforces.com/problemset/problem/771/D) | 2500 | dp | 73 | 10 / 6.2 | 9 / 9.0 | 12 / 13 | 47 / 59 | 14 / 5.9 | 8 / 5.3 | 5 / 5.8 | 3 / 3.2 |
| [Battle Lemmings](dynamic-programming/plain/battle-lemmings/main.tz) | [1420/E](https://codeforces.com/problemset/problem/1420/E) | 2500 | dp, greedy | 26 | 161 / 7.6 | 241 / 7.6 | 220 / 17 | 509 / 119 | 177 / 7.4 | 127 / 7.7 | 142 / 5.9 | 144 / 6.3 |
| [Liars and Serge](dynamic-programming/plain/liars-and-serge/main.tz) | [256/D](https://codeforces.com/problemset/problem/256/D) | 2700 | dp | 100 | 1049 / 5.8 | 808 / 5.3 | 984 / 11 | 7488 / 86 | 785 / 5.5 | 892 / 6.4 | 926 / 3.5 | 1048 / 2.7 |
| [R3D3’s Summer Adventure](dynamic-programming/plain/r3d3s-summer-adventure/main.tz) | [717/B](https://codeforces.com/problemset/problem/717/B) | 2700 | dp, greedy | 85 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 56 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Maxim and Calculator](dynamic-programming/plain/maxim-and-calculator/main.tz) | [261/E](https://codeforces.com/problemset/problem/261/E) | 2800 | brute force, dp, two pointers | 74 | 695 / 72 | 527 / 57 | 595 / 123 | 1629 / 383 | 616 / 61 | 566 / 57 | 521 / 64 | 491 / 93 |
| [Yaroslav and Arrangements](dynamic-programming/plain/yaroslav-and-arrangements/main.tz) | [301/E](https://codeforces.com/problemset/problem/301/E) | 2800 | dp | 28 | 47 / 12 | 42 / 17 | 40 / 27 | 130 / 135 | 79 / 16 | 38 / 12 | 31 / 15 | 26 / 14 |
| [Bears and Juice](dynamic-programming/plain/bears-and-juice/main.tz) | [643/F](https://codeforces.com/problemset/problem/643/F) | 2900 | dp, math, meet-in-the-middle | 33 | 172 / 4.1 | 152 / 4.2 | 157 / 5.6 | 200 / 57 | 157 / 3.9 | 180 / 4.2 | 152 / 2.1 | 170 / 2.5 |
| [Strange Function](dynamic-programming/plain/strange-function/main.tz) | [1310/E](https://codeforces.com/problemset/problem/1310/E) | 2900 | dp | 167 | 144 / 4.1 | 739 / 4.8 | 778 / 47 | 343 / 63 | 532 / 4.4 | 142 / 4.2 | 454 / 2.3 | 213 / 2.5 |
| [Lucky Numbers (Easy Version)](dynamic-programming/plain/lucky-numbers-easy-version/main.tz) | [1428/G1](https://codeforces.com/problemset/problem/1428/G1) | 2900 | dp, greedy | 46 | 39 / 11 | 43 / 11 | 50 / 14 | 101 / 79 | 30 / 11 | 30 / 11 | 38 / 9.4 | 32 / 8.3 |
| [Ones](dynamic-programming/plain/ones/main.tz) | [1487/F](https://codeforces.com/problemset/problem/1487/F) | 2900 | dp, greedy, shortest paths | 82 | 15 / 4.6 | 5 / 4.7 | 6 / 6.2 | 54 / 59 | 5 / 3.9 | 8 / 4.3 | 2 / 2.6 | 2 / 0.9 |
| [Jellyfish and Hack](dynamic-programming/plain/jellyfish-and-hack/main.tz) | [1874/E](https://codeforces.com/problemset/problem/1874/E) | 3000 | dp, math | 102 | 1872 / 4.8 | 1448 / 4.7 | 1568 / 11 | 3057 / 66 | 1488 / 4.3 | 1522 / 4.3 | 1549 / 2.3 | 2267 / 0.9 |
| [Student's Camp](dynamic-programming/plain/students-camp/main.tz) | [708/E](https://codeforces.com/problemset/problem/708/E) | 3100 | dp, math | 67 | 20 / 6.1 | 15 / 6.0 | 17 / 11 | 136 / 66 | 13 / 5.1 | 24 / 5.3 | 11 / 3.3 | 10 / 2.1 |

### Dynamic programming: masks and matrices

Folder `dynamic-programming/masks-and-matrices`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Petr and a Combination Lock](dynamic-programming/masks-and-matrices/petr-and-a-combination-lock/main.tz) | [1097/B](https://codeforces.com/problemset/problem/1097/B) | 1200 | bitmasks, brute force, dp | 46 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Tetrahedron](dynamic-programming/masks-and-matrices/tetrahedron/main.tz) | [166/E](https://codeforces.com/problemset/problem/166/E) | 1500 | dp, math, matrices | 36 | 27 / 4.1 | 28 / 4.2 | 27 / 5.4 | 167 / 57 | 28 / 3.9 | 27 / 4.2 | 27 / 2.2 | 28 / 0.4 |
| [Little Girl and Maximum XOR](dynamic-programming/masks-and-matrices/little-girl-and-maximum-xor/main.tz) | [276/D](https://codeforces.com/problemset/problem/276/D) | 1700 | bitmasks, dp, greedy, implementation, math | 61 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [XOR Equation](dynamic-programming/masks-and-matrices/xor-equation/main.tz) | [627/A](https://codeforces.com/problemset/problem/627/A) | 1700 | dp, math | 71 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Baby Ehab Partitions Again](dynamic-programming/masks-and-matrices/baby-ehab-partitions-again/main.tz) | [1516/C](https://codeforces.com/problemset/problem/1516/C) | 1700 | bitmasks, constructive algorithms, dp, math | 45 | 11 / 5.2 | 8 / 4.2 | 12 / 5.6 | 42 / 56 | 22 / 3.9 | 6 / 4.2 | 17 / 2.1 | 9 / 0.5 |
| [Once Again...](dynamic-programming/masks-and-matrices/once-again/main.tz) | [582/B](https://codeforces.com/problemset/problem/582/B) | 1900 | constructive algorithms, dp, matrices | 48 | 5 / 4.1 | 4 / 4.2 | 6 / 5.5 | 34 / 56 | 5 / 3.9 | 4 / 4.3 | 3 / 2.2 | 2 / 0.3 |
| [Petya and Spiders](dynamic-programming/masks-and-matrices/petya-and-spiders/main.tz) | [111/C](https://codeforces.com/problemset/problem/111/C) | 2100 | bitmasks, dp, dsu | 165 | 6 / 4.2 | 6 / 4.2 | 6 / 5.7 | 46 / 58 | 6 / 3.9 | 5 / 4.2 | 3 / 2.2 | 2 / 0.3 |
| [Anya and Cubes](dynamic-programming/masks-and-matrices/anya-and-cubes/main.tz) | [525/E](https://codeforces.com/problemset/problem/525/E) | 2100 | binary search, bitmasks, brute force, dp, math, meet-in-the-middle | 102 | 29 / 20 | 32 / 26 | 36 / 16 | 620 / 220 | 32 / 14 | 17 / 13 | 24 / 23 | 11 / 15 |
| [Magic Gems](dynamic-programming/masks-and-matrices/magic-gems/main.tz) | [1117/D](https://codeforces.com/problemset/problem/1117/D) | 2100 | dp, math, matrices | 37 | 4 / 4.1 | 5 / 4.2 | 6 / 5.7 | 62 / 62 | 5 / 3.9 | 5 / 4.2 | 2 / 2.1 | 2 / 0.3 |
| [The Minimum Number of Variables](dynamic-programming/masks-and-matrices/the-minimum-number-of-variables/main.tz) | [279/D](https://codeforces.com/problemset/problem/279/D) | 2200 | bitmasks, dp | 70 | 50 / 68 | 36 / 36 | 59 / 70 | 139 / 124 | 43 / 67 | 44 / 68 | 30 / 34 | 27 / 33 |
| [Felicity's Big Secret Revealed](dynamic-programming/masks-and-matrices/felicitys-big-secret-revealed/main.tz) | [757/D](https://codeforces.com/problemset/problem/757/D) | 2200 | bitmasks, dp | 104 | 207 / 60 | 135 / 60 | 159 / 63 | 368 / 115 | 145 / 59 | 131 / 60 | 128 / 58 | 146 / 56 |
| [Bear in the Field](dynamic-programming/masks-and-matrices/bear-in-the-field/main.tz) | [385/E](https://codeforces.com/problemset/problem/385/E) | 2300 | math, matrices | 50 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 30 / 56 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Crime Management](dynamic-programming/masks-and-matrices/crime-management/main.tz) | [107/D](https://codeforces.com/problemset/problem/107/D) | 2400 | dp, graphs, matrices | 78 | 113 / 4.3 | 64 / 4.3 | 83 / 11 | 291 / 64 | 75 / 4.0 | 78 / 4.3 | 65 / 2.3 | 92 / 0.6 |
| [Hongcow Buys a Deck of Cards](dynamic-programming/masks-and-matrices/hongcow-buys-a-deck-of-cards/main.tz) | [744/C](https://codeforces.com/problemset/problem/744/C) | 2400 | bitmasks, brute force, dp | 294 | 47 / 65 | 40 / 64 | 46 / 67 | 106 / 120 | 53 / 66 | 41 / 64 | 39 / 62 | 41 / 61 |
| [Dead Ends](dynamic-programming/masks-and-matrices/dead-ends/main.tz) | [53/E](https://codeforces.com/problemset/problem/53/E) | 2500 | bitmasks, dp | 32 | 7 / 12 | 9 / 12 | 14 / 15 | 41 / 63 | 9 / 12 | 7 / 12 | 5 / 9.9 | 4 / 9.8 |
| [Flags](dynamic-programming/masks-and-matrices/flags/main.tz) | [93/D](https://codeforces.com/problemset/problem/93/D) | 2500 | dp, math, matrices | 90 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 34 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Jeff and Brackets](dynamic-programming/masks-and-matrices/jeff-and-brackets/main.tz) | [351/C](https://codeforces.com/problemset/problem/351/C) | 2500 | dp, matrices | 28 | 4 / 4.2 | 4 / 4.2 | 5 / 5.9 | 34 / 57 | 5 / 3.9 | 5 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Wise Men (Easy Version)](dynamic-programming/masks-and-matrices/wise-men-easy-version/main.tz) | [1326/F1](https://codeforces.com/problemset/problem/1326/F1) | 2600 | bitmasks, brute force, dp, meet-in-the-middle | 7 | 22 / 11 | 31 / 7.5 | 19 / 14 | 137 / 67 | 16 / 7.2 | 19 / 7.7 | 11 / 5.7 | 9 / 6.2 |
| [Formalism for Formalism](dynamic-programming/masks-and-matrices/formalism-for-formalism/main.tz) | [1679/F](https://codeforces.com/problemset/problem/1679/F) | 2600 | bitmasks, dp, math | 22 | 38 / 4.1 | 530 / 4.3 | 639 / 15 | 405 / 71 | 692 / 4.0 | 651 / 4.3 | 702 / 2.1 | 759 / 0.3 |
| [Fox and Perfect Sets](dynamic-programming/masks-and-matrices/fox-and-perfect-sets/main.tz) | [388/D](https://codeforces.com/problemset/problem/388/D) | 2700 | math | 55 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Stairs and Lines](dynamic-programming/masks-and-matrices/stairs-and-lines/main.tz) | [498/E](https://codeforces.com/problemset/problem/498/E) | 2700 | dp, matrices | 50 | 48 / 4.6 | 31 / 4.2 | 37 / 8.5 | 564 / 62 | 35 / 3.9 | 37 / 4.4 | 30 / 2.3 | 39 / 0.7 |
| [Another Meme Problem](dynamic-programming/masks-and-matrices/another-meme-problem/main.tz) | [1194/G](https://codeforces.com/problemset/problem/1194/G) | 2700 | dp | 22 | 13 / 4.2 | 13 / 4.2 | 19 / 10 | 76 / 60 | 14 / 3.9 | 13 / 4.3 | 10 / 2.2 | 10 / 0.4 |
| [Neko Rules the Catniverse (Small Version)](dynamic-programming/masks-and-matrices/neko-rules-the-catniverse-small-version/main.tz) | [1152/F1](https://codeforces.com/problemset/problem/1152/F1) | 2800 | bitmasks, dp, matrices | 85 | 49 / 4.1 | 78 / 4.2 | 73 / 21 | 206 / 59 | 83 / 3.9 | 60 / 4.2 | 68 / 2.2 | 44 / 0.4 |
| [Subsequences Return](dynamic-programming/masks-and-matrices/subsequences-return/main.tz) | [497/E](https://codeforces.com/problemset/problem/497/E) | 2900 | dp, matrices | 60 | 85 / 7.8 | 28 / 7.6 | 33 / 12 | 473 / 96 | 37 / 7.5 | 33 / 8.5 | 25 / 5.6 | 31 / 7.8 |
| [Neko Rules the Catniverse (Large Version)](dynamic-programming/masks-and-matrices/neko-rules-the-catniverse-large-version/main.tz) | [1152/F2](https://codeforces.com/problemset/problem/1152/F2) | 3000 | bitmasks, dp, matrices | 160 | 21 / 4.2 | 14 / 4.2 | 21 / 7.0 | 217 / 58 | 15 / 3.9 | 17 / 4.2 | 13 / 2.2 | 15 / 0.4 |
| [Parallel Universes (Hard)](dynamic-programming/masks-and-matrices/parallel-universes-hard/main.tz) | [1184/D2](https://codeforces.com/problemset/problem/1184/D2) | 3100 | math, matrices | 30 | 100 / 67 | 68 / 66 | 81 / 71 | 887 / 254 | 76 / 66 | 81 / 71 | 69 / 63 | 67 / 64 |
| [Harry The Potter](dynamic-programming/masks-and-matrices/harry-the-potter/main.tz) | [1286/F](https://codeforces.com/problemset/problem/1286/F) | 3100 | brute force, constructive algorithms, dp, fft, implementation, math | 89 | 177 / 14 | 151 / 5.8 | 147 / 16 | 376 / 73 | 157 / 13 | 168 / 13 | 169 / 3.1 | 174 / 1.3 |
| [Max Correct Set](dynamic-programming/masks-and-matrices/max-correct-set/main.tz) | [1463/F](https://codeforces.com/problemset/problem/1463/F) | 3100 | bitmasks, dp, math | 203 | 168 / 68 | 171 / 36 | 123 / 71 | 276 / 120 | 138 / 67 | 285 / 68 | 95 / 34 | 82 / 33 |
| [Wise Men (Hard Version)](dynamic-programming/masks-and-matrices/wise-men-hard-version/main.tz) | [1326/F2](https://codeforces.com/problemset/problem/1326/F2) | 3200 | bitmasks, dp, math | 5 | 3 / 4.1 | 4 / 4.4 | 4 / 5.6 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Zero-XOR Array](dynamic-programming/masks-and-matrices/zero-xor-array/main.tz) | [1431/J](https://codeforces.com/problemset/problem/1431/J) | 3400 | *special, dp | 131 | 168 / 4.1 | 172 / 4.2 | 275 / 11 | 2028 / 63 | 178 / 3.9 | 225 / 4.3 | 164 / 2.1 | 256 / 0.3 |
| [Making Shapes](dynamic-programming/masks-and-matrices/making-shapes/main.tz) | [1290/F](https://codeforces.com/problemset/problem/1290/F) | 3500 | dp | 42 | 10 / 4.3 | 8 / 4.2 | 14 / 9.7 | 93 / 64 | 9 / 3.9 | 19 / 4.2 | 5 / 2.3 | 7 / 0.5 |
| [Mark and Spaceship](dynamic-programming/masks-and-matrices/mark-and-spaceship/main.tz) | [1854/F](https://codeforces.com/problemset/problem/1854/F) | 3500 | brute force, dp | 18 | 4620 / 29 | 574 / 32 | 1034 / 84 | 5732 / 267 | 1426 / 62 | 907 / 23 | 430 / 31 | 290 / 28 |

### Number theory: divisors and remainders

Folder `number-theory/divisors-and-remainders`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Complicated GCD](number-theory/divisors-and-remainders/complicated-gcd/main.tz) | [664/A](https://codeforces.com/problemset/problem/664/A) | 800 | math, number theory | 28 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Taymyr is calling you](number-theory/divisors-and-remainders/taymyr-is-calling-you/main.tz) | [764/A](https://codeforces.com/problemset/problem/764/A) | 800 | brute force, implementation, math | 32 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [I'm bored with life](number-theory/divisors-and-remainders/im-bored-with-life/main.tz) | [822/A](https://codeforces.com/problemset/problem/822/A) | 800 | implementation, math, number theory | 59 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Division](number-theory/divisors-and-remainders/lucky-division/main.tz) | [122/A](https://codeforces.com/problemset/problem/122/A) | 1000 | brute force, number theory | 36 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Fox and Number Game](number-theory/divisors-and-remainders/fox-and-number-game/main.tz) | [389/A](https://codeforces.com/problemset/problem/389/A) | 1000 | greedy, math | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Multiplication Table](number-theory/divisors-and-remainders/multiplication-table-577-a/main.tz) | [577/A](https://codeforces.com/problemset/problem/577/A) | 1000 | implementation, number theory | 47 | 4 / 4.5 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Arpa’s hard exam and Mehrdad’s naive cheat](number-theory/divisors-and-remainders/arpas-hard-exam-and-mehrdads-naive-cheat/main.tz) | [742/A](https://codeforces.com/problemset/problem/742/A) | 1000 | implementation, math, number theory | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 2.2 |
| [Irrational problem](number-theory/divisors-and-remainders/irrational-problem/main.tz) | [68/A](https://codeforces.com/problemset/problem/68/A) | 1100 | implementation, number theory | 41 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Ebony and Ivory](number-theory/divisors-and-remainders/ebony-and-ivory/main.tz) | [633/A](https://codeforces.com/problemset/problem/633/A) | 1100 | brute force, math, number theory | 134 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Alyona and Numbers](number-theory/divisors-and-remainders/alyona-and-numbers/main.tz) | [682/A](https://codeforces.com/problemset/problem/682/A) | 1100 | constructive algorithms, math, number theory | 128 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 2 / 0.4 |
| [Blown Garland](number-theory/divisors-and-remainders/blown-garland/main.tz) | [758/B](https://codeforces.com/problemset/problem/758/B) | 1100 | brute force, implementation, number theory | 65 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [k-rounding](number-theory/divisors-and-remainders/k-rounding/main.tz) | [858/A](https://codeforces.com/problemset/problem/858/A) | 1100 | brute force, math, number theory | 96 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Perfect Number](number-theory/divisors-and-remainders/perfect-number/main.tz) | [919/B](https://codeforces.com/problemset/problem/919/B) | 1100 | binary search, brute force, dp, implementation, number theory | 35 | 43 / 4.1 | 56 / 4.2 | 49 / 5.4 | 160 / 57 | 40 / 3.9 | 42 / 4.2 | 53 / 2.1 | 90 / 0.3 |
| [Weird Subtraction Process](number-theory/divisors-and-remainders/weird-subtraction-process/main.tz) | [946/B](https://codeforces.com/problemset/problem/946/B) | 1100 | math, number theory | 81 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Fortune Telling](number-theory/divisors-and-remainders/fortune-telling/main.tz) | [59/B](https://codeforces.com/problemset/problem/59/B) | 1200 | implementation, number theory | 43 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Pseudorandom Sequence Period](number-theory/divisors-and-remainders/pseudorandom-sequence-period/main.tz) | [172/B](https://codeforces.com/problemset/problem/172/B) | 1200 | *special, implementation, number theory | 56 | 4 / 4.3 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.4 | 1 / 2.2 | 1 / 0.5 |
| [Two Bags of Potatoes](number-theory/divisors-and-remainders/two-bags-of-potatoes/main.tz) | [239/A](https://codeforces.com/problemset/problem/239/A) | 1200 | greedy, implementation, math | 40 | 4 / 4.2 | 4 / 4.2 | 7 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.3 | 1 / 0.4 |
| [The Wall](number-theory/divisors-and-remainders/the-wall/main.tz) | [340/A](https://codeforces.com/problemset/problem/340/A) | 1200 | math | 35 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [The Monster](number-theory/divisors-and-remainders/the-monster/main.tz) | [787/A](https://codeforces.com/problemset/problem/787/A) | 1200 | brute force, math, number theory | 58 | 7 / 11 | 4 / 4.3 | 4 / 5.4 | 36 / 66 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Treasure Hunt](number-theory/divisors-and-remainders/treasure-hunt/main.tz) | [817/A](https://codeforces.com/problemset/problem/817/A) | 1200 | implementation, math, number theory | 61 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [LCM](number-theory/divisors-and-remainders/lcm/main.tz) | [1068/B](https://codeforces.com/problemset/problem/1068/B) | 1200 | math, number theory | 52 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 31 / 56 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Nirvana](number-theory/divisors-and-remainders/nirvana/main.tz) | [1143/B](https://codeforces.com/problemset/problem/1143/B) | 1200 | brute force, math, number theory | 47 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Heidi Learns Hashing (Easy)](number-theory/divisors-and-remainders/heidi-learns-hashing-easy/main.tz) | [1184/A1](https://codeforces.com/problemset/problem/1184/A1) | 1200 | brute force, math, number theory | 49 | 5 / 4.1 | 5 / 4.2 | 6 / 5.5 | 36 / 56 | 5 / 3.9 | 5 / 4.2 | 2 / 2.2 | 2 / 0.4 |
| [Easy Number Challenge](number-theory/divisors-and-remainders/easy-number-challenge/main.tz) | [236/B](https://codeforces.com/problemset/problem/236/B) | 1300 | implementation, number theory | 102 | 12 / 12 | 16 / 11 | 15 / 14 | 53 / 63 | 13 / 11 | 13 / 11 | 14 / 9.5 | 14 / 7.9 |
| [A Trivial Problem](number-theory/divisors-and-remainders/a-trivial-problem/main.tz) | [633/B](https://codeforces.com/problemset/problem/633/B) | 1300 | brute force, constructive algorithms, math, number theory | 68 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Position in Fraction](number-theory/divisors-and-remainders/position-in-fraction/main.tz) | [900/B](https://codeforces.com/problemset/problem/900/B) | 1300 | math, number theory | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [New Year's Eve](number-theory/divisors-and-remainders/new-years-eve/main.tz) | [912/B](https://codeforces.com/problemset/problem/912/B) | 1300 | bitmasks, constructive algorithms, number theory | 58 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Chilly Willy](number-theory/divisors-and-remainders/chilly-willy/main.tz) | [248/B](https://codeforces.com/problemset/problem/248/B) | 1400 | math, number theory | 41 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Routine Problem](number-theory/divisors-and-remainders/routine-problem/main.tz) | [337/B](https://codeforces.com/problemset/problem/337/B) | 1400 | greedy, math, number theory | 34 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [k-th divisor](number-theory/divisors-and-remainders/k-th-divisor/main.tz) | [762/A](https://codeforces.com/problemset/problem/762/A) | 1400 | math, number theory | 96 | 44 / 4.1 | 44 / 4.2 | 47 / 5.4 | 271 / 57 | 45 / 3.9 | 44 / 4.2 | 43 / 2.1 | 43 / 0.4 |
| [New Year and the Sphere Transmission](number-theory/divisors-and-remainders/new-year-and-the-sphere-transmission/main.tz) | [1091/C](https://codeforces.com/problemset/problem/1091/C) | 1400 | math, number theory | 22 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Everyone is a Winner!](number-theory/divisors-and-remainders/everyone-is-a-winner/main.tz) | [1263/C](https://codeforces.com/problemset/problem/1263/C) | 1400 | binary search, math, meet-in-the-middle, number theory | 16 | 4 / 4.2 | 4 / 4.2 | 8 / 5.5 | 30 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Little Dima and Equation](number-theory/divisors-and-remainders/little-dima-and-equation/main.tz) | [460/B](https://codeforces.com/problemset/problem/460/B) | 1500 | brute force, implementation, math, number theory | 48 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [LCM Challenge](number-theory/divisors-and-remainders/lcm-challenge/main.tz) | [235/A](https://codeforces.com/problemset/problem/235/A) | 1600 | number theory | 87 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Quiz](number-theory/divisors-and-remainders/quiz/main.tz) | [337/C](https://codeforces.com/problemset/problem/337/C) | 1600 | binary search, greedy, math, matrices, number theory | 73 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Rational Resistance](number-theory/divisors-and-remainders/rational-resistance/main.tz) | [343/A](https://codeforces.com/problemset/problem/343/A) | 1600 | math, number theory | 53 | 4 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Modular Equations](number-theory/divisors-and-remainders/modular-equations/main.tz) | [495/B](https://codeforces.com/problemset/problem/495/B) | 1600 | math, number theory | 37 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Divisibility](number-theory/divisors-and-remainders/divisibility/main.tz) | [597/A](https://codeforces.com/problemset/problem/597/A) | 1600 | math | 81 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Block Towers](number-theory/divisors-and-remainders/block-towers/main.tz) | [626/C](https://codeforces.com/problemset/problem/626/C) | 1600 | brute force, greedy, math, number theory | 78 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 33 / 56 | 5 / 3.9 | 5 / 4.2 | 3 / 2.1 | 3 / 0.3 |
| [Joty and Chocolate](number-theory/divisors-and-remainders/joty-and-chocolate/main.tz) | [678/C](https://codeforces.com/problemset/problem/678/C) | 1600 | implementation, math, number theory | 185 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Cave Painting](number-theory/divisors-and-remainders/cave-painting/main.tz) | [922/C](https://codeforces.com/problemset/problem/922/C) | 1600 | brute force, number theory | 90 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Nastya Studies Informatics](number-theory/divisors-and-remainders/nastya-studies-informatics/main.tz) | [992/B](https://codeforces.com/problemset/problem/992/B) | 1600 | math, number theory | 108 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Divide Candies](number-theory/divisors-and-remainders/divide-candies/main.tz) | [1056/B](https://codeforces.com/problemset/problem/1056/B) | 1600 | math, number theory | 20 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Product 1 Modulo N](number-theory/divisors-and-remainders/product-1-modulo-n/main.tz) | [1514/C](https://codeforces.com/problemset/problem/1514/C) | 1600 | greedy, number theory | 8 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Iterated Linear Function](number-theory/divisors-and-remainders/iterated-linear-function/main.tz) | [678/D](https://codeforces.com/problemset/problem/678/D) | 1700 | math, number theory | 36 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Monitor](number-theory/divisors-and-remainders/monitor/main.tz) | [16/C](https://codeforces.com/problemset/problem/16/C) | 1800 | binary search, number theory | 39 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Very Interesting Game](number-theory/divisors-and-remainders/very-interesting-game/main.tz) | [117/B](https://codeforces.com/problemset/problem/117/B) | 1800 | brute force, number theory | 94 | 27 / 4.1 | 27 / 4.2 | 31 / 5.4 | 167 / 56 | 28 / 3.9 | 27 / 4.2 | 27 / 2.1 | 26 / 0.4 |
| [Moodular Arithmetic](number-theory/divisors-and-remainders/moodular-arithmetic/main.tz) | [603/B](https://codeforces.com/problemset/problem/603/B) | 1800 | combinatorics, dfs and similar, dsu, math, number theory | 54 | 6 / 4.1 | 6 / 4.2 | 7 / 5.4 | 39 / 56 | 6 / 3.9 | 6 / 4.2 | 3 / 2.1 | 3 / 0.3 |
| [Fun with Integers](number-theory/divisors-and-remainders/fun-with-integers/main.tz) | [1062/D](https://codeforces.com/problemset/problem/1062/D) | 1800 | dfs and similar, graphs, implementation, math | 40 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Neko does Maths](number-theory/divisors-and-remainders/neko-does-maths/main.tz) | [1152/C](https://codeforces.com/problemset/problem/1152/C) | 1800 | brute force, math, number theory | 108 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Chocolate](number-theory/divisors-and-remainders/chocolate-490-d/main.tz) | [490/D](https://codeforces.com/problemset/problem/490/D) | 1900 | brute force, dfs and similar, math, meet-in-the-middle, number theory | 106 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Vanya and Scales](number-theory/divisors-and-remainders/vanya-and-scales/main.tz) | [552/C](https://codeforces.com/problemset/problem/552/C) | 1900 | brute force, dp, greedy, math, meet-in-the-middle, number theory | 122 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Maximal GCD](number-theory/divisors-and-remainders/maximal-gcd/main.tz) | [803/C](https://codeforces.com/problemset/problem/803/C) | 1900 | constructive algorithms, greedy, math | 131 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Lucky Days](number-theory/divisors-and-remainders/lucky-days/main.tz) | [1055/C](https://codeforces.com/problemset/problem/1055/C) | 1900 | math, number theory | 30 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Digital Root](number-theory/divisors-and-remainders/digital-root/main.tz) | [10/C](https://codeforces.com/problemset/problem/10/C) | 2000 | number theory | 40 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 111 / 57 | 5 / 3.9 | 5 / 4.2 | 2 / 2.1 | 2 / 0.4 |
| [Number Transformation](number-theory/divisors-and-remainders/number-transformation/main.tz) | [251/C](https://codeforces.com/problemset/problem/251/C) | 2000 | dp, greedy, number theory | 62 | 26 / 8.3 | 25 / 8.7 | 57 / 19 | 419 / 197 | 28 / 9.9 | 25 / 8.7 | 21 / 4.9 | 22 / 5.0 |
| [Multicolored Markers](number-theory/divisors-and-remainders/multicolored-markers/main.tz) | [1029/F](https://codeforces.com/problemset/problem/1029/F) | 2000 | binary search, brute force, math, number theory | 48 | 59 / 4.1 | 59 / 4.2 | 60 / 5.4 | 340 / 57 | 59 / 3.9 | 59 / 4.2 | 57 / 2.1 | 57 / 0.4 |
| [Chessboard Billiard](number-theory/divisors-and-remainders/chessboard-billiard/main.tz) | [74/C](https://codeforces.com/problemset/problem/74/C) | 2100 | dfs and similar, dsu, graphs, number theory | 64 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Unsolvable](number-theory/divisors-and-remainders/unsolvable/main.tz) | [225/E](https://codeforces.com/problemset/problem/225/E) | 2100 | math, number theory | 40 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Congruence Equation](number-theory/divisors-and-remainders/congruence-equation/main.tz) | [919/E](https://codeforces.com/problemset/problem/919/E) | 2100 | chinese remainder theorem, math, number theory | 60 | 12 / 4.1 | 11 / 4.2 | 12 / 5.5 | 68 / 56 | 11 / 3.9 | 11 / 4.2 | 9 / 2.1 | 9 / 0.4 |
| [Sum of Remainders](number-theory/divisors-and-remainders/sum-of-remainders/main.tz) | [616/E](https://codeforces.com/problemset/problem/616/E) | 2200 | implementation, math, number theory | 23 | 39 / 4.1 | 45 / 4.2 | 51 / 5.5 | 183 / 57 | 49 / 3.9 | 51 / 4.2 | 46 / 2.1 | 52 / 0.4 |
| [Kate and imperfection](number-theory/divisors-and-remainders/kate-and-imperfection/main.tz) | [1333/F](https://codeforces.com/problemset/problem/1333/F) | 2200 | greedy, implementation, math, number theory, sortings, two pointers | 25 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Product Oriented Recurrence](number-theory/divisors-and-remainders/product-oriented-recurrence/main.tz) | [1182/E](https://codeforces.com/problemset/problem/1182/E) | 2300 | dp, math, matrices, number theory | 45 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Cube Problem](number-theory/divisors-and-remainders/cube-problem/main.tz) | [293/C](https://codeforces.com/problemset/problem/293/C) | 2400 | brute force, math, number theory | 64 | 11 / 4.1 | 18 / 4.2 | 13 / 5.4 | 67 / 57 | 18 / 3.9 | 11 / 4.2 | 16 / 2.1 | 9 / 0.3 |
| [Alice, Bob, Oranges and Apples](number-theory/divisors-and-remainders/alice-bob-oranges-and-apples/main.tz) | [585/C](https://codeforces.com/problemset/problem/585/C) | 2400 | number theory | 54 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Geometrical Progression](number-theory/divisors-and-remainders/geometrical-progression/main.tz) | [758/F](https://codeforces.com/problemset/problem/758/F) | 2400 | brute force, math, number theory | 109 | 102 / 4.2 | 107 / 4.2 | 121 / 5.5 | 139 / 57 | 63 / 3.9 | 105 / 4.2 | 105 / 2.2 | 112 / 0.3 |
| [Shaass and Painter Robot](number-theory/divisors-and-remainders/shaass-and-painter-robot/main.tz) | [294/D](https://codeforces.com/problemset/problem/294/D) | 2500 | brute force, implementation, number theory | 68 | 37 / 10 | 13 / 8.0 | 23 / 12 | 75 / 75 | 42 / 8.8 | 8 / 6.2 | 12 / 5.3 | 5 / 2.9 |
| [Two Arithmetic Progressions](number-theory/divisors-and-remainders/two-arithmetic-progressions/main.tz) | [710/D](https://codeforces.com/problemset/problem/710/D) | 2500 | math, number theory | 137 | 4 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Polygons](number-theory/divisors-and-remainders/polygons/main.tz) | [1208/G](https://codeforces.com/problemset/problem/1208/G) | 2800 | greedy, math, number theory | 48 | 87 / 34 | 21 / 18 | 48 / 14 | 185 / 128 | 44 / 11 | 51 / 19 | 16 / 17 | 20 / 13 |
| [Long Binary String](number-theory/divisors-and-remainders/long-binary-string/main.tz) | [1698/G](https://codeforces.com/problemset/problem/1698/G) | 2900 | bitmasks, math, matrices, meet-in-the-middle, number theory | 24 | 20 / 14 | 21 / 18 | 18 / 16 | 204 / 107 | 34 / 20 | 15 / 13 | 16 / 15 | 7 / 9.7 |
| [Strange Triples](number-theory/divisors-and-remainders/strange-triples/main.tz) | [1796/F](https://codeforces.com/problemset/problem/1796/F) | 2900 | brute force, math, number theory | 40 | 27 / 4.1 | 28 / 4.2 | 34 / 5.4 | 129 / 60 | 29 / 3.9 | 28 / 4.3 | 29 / 2.2 | 33 / 0.4 |

### Number theory: primes

Folder `number-theory/primes`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Bachgold Problem](number-theory/primes/bachgold-problem/main.tz) | [749/A](https://codeforces.com/problemset/problem/749/A) | 800 | greedy, implementation, math, number theory | 29 | 3 / 4.2 | 3 / 4.2 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.3 | 1 / 0.4 |
| [Almost Prime](number-theory/primes/almost-prime/main.tz) | [26/A](https://codeforces.com/problemset/problem/26/A) | 900 | number theory | 23 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Noldbach problem](number-theory/primes/noldbach-problem/main.tz) | [17/A](https://codeforces.com/problemset/problem/17/A) | 1000 | brute force, math, number theory | 35 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Rectangular Game](number-theory/primes/rectangular-game/main.tz) | [177/B1](https://codeforces.com/problemset/problem/177/B1) | 1000 | number theory | 26 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Square Difference](number-theory/primes/square-difference/main.tz) | [1033/B](https://codeforces.com/problemset/problem/1033/B) | 1100 | math, number theory | 59 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 38 / 56 | 5 / 3.9 | 5 / 4.2 | 3 / 2.1 | 2 / 0.3 |
| [Sherlock and his girlfriend](number-theory/primes/sherlock-and-his-girlfriend/main.tz) | [776/B](https://codeforces.com/problemset/problem/776/B) | 1200 | constructive algorithms, number theory | 27 | 4 / 4.3 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Fox Dividing Cheese](number-theory/primes/fox-dividing-cheese/main.tz) | [371/B](https://codeforces.com/problemset/problem/371/B) | 1300 | math, number theory | 54 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 2 / 2.1 | 1 / 0.3 |
| [Duff in Love](number-theory/primes/duff-in-love/main.tz) | [588/B](https://codeforces.com/problemset/problem/588/B) | 1300 | math | 53 | 5 / 4.1 | 5 / 4.2 | 8 / 5.4 | 39 / 56 | 5 / 3.9 | 5 / 4.2 | 3 / 2.2 | 5 / 0.3 |
| [Cows and Primitive Roots](number-theory/primes/cows-and-primitive-roots/main.tz) | [284/A](https://codeforces.com/problemset/problem/284/A) | 1400 | implementation, math, number theory | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vile Grasshoppers](number-theory/primes/vile-grasshoppers/main.tz) | [937/B](https://codeforces.com/problemset/problem/937/B) | 1400 | brute force, math, number theory | 58 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 34 / 55 | 5 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Math](number-theory/primes/math/main.tz) | [1062/B](https://codeforces.com/problemset/problem/1062/B) | 1500 | greedy, math, number theory | 58 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 31 / 55 | 5 / 3.9 | 5 / 4.2 | 2 / 2.2 | 3 / 0.3 |
| [Tile Painting](number-theory/primes/tile-painting/main.tz) | [1242/A](https://codeforces.com/problemset/problem/1242/A) | 1500 | constructive algorithms, math, number theory | 62 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 37 / 56 | 5 / 3.9 | 5 / 4.2 | 2 / 2.2 | 2 / 0.3 |
| [ucyhf](number-theory/primes/ucyhf/main.tz) | [171/F](https://codeforces.com/problemset/problem/171/F) | 1600 | *special, brute force, implementation, number theory | 40 | 11 / 5.1 | 8 / 4.9 | 9 / 6.3 | 48 / 67 | 8 / 3.9 | 8 / 4.9 | 6 / 2.9 | 5 / 1.2 |
| [Primes on Interval](number-theory/primes/primes-on-interval/main.tz) | [237/C](https://codeforces.com/problemset/problem/237/C) | 1600 | binary search, number theory, two pointers | 55 | 21 / 22 | 14 / 13 | 18 / 26 | 65 / 95 | 16 / 15 | 13 / 14 | 13 / 11 | 11 / 10 |
| [Primes or Palindromes?](number-theory/primes/primes-or-palindromes/main.tz) | [568/A](https://codeforces.com/problemset/problem/568/A) | 1600 | brute force, implementation, math, number theory | 27 | 10 / 4.9 | 10 / 4.9 | 12 / 6.6 | 58 / 67 | 11 / 3.9 | 11 / 5.0 | 8 / 3.2 | 7 / 1.5 |
| [Taxes](number-theory/primes/taxes/program.tz) | [735/D](https://codeforces.com/problemset/problem/735/D) | 1600 | number theory | 85 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Primal Sport](number-theory/primes/primal-sport/main.tz) | [923/A](https://codeforces.com/problemset/problem/923/A) | 1700 | math, number theory | 50 | 7 / 11 | 7 / 11 | 8 / 14 | 39 / 62 | 6 / 11 | 6 / 11 | 6 / 9.3 | 5 / 7.6 |
| [Trailing Loves (or L'oeufs?)](number-theory/primes/trailing-loves-or-loeufs/main.tz) | [1114/C](https://codeforces.com/problemset/problem/1114/C) | 1700 | brute force, implementation, math, number theory | 75 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 43 / 57 | 5 / 3.9 | 5 / 4.2 | 2 / 2.1 | 3 / 0.3 |
| [Primes and Multiplication](number-theory/primes/primes-and-multiplication/main.tz) | [1228/C](https://codeforces.com/problemset/problem/1228/C) | 1700 | math, number theory | 50 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [My pretty girl Noora](number-theory/primes/my-pretty-girl-noora/main.tz) | [822/D](https://codeforces.com/problemset/problem/822/D) | 1800 | brute force, dp, greedy, math, number theory | 66 | 66 / 94 | 67 / 107 | 46 / 83 | 1784 / 433 | 43 / 80 | 45 / 80 | 123 / 79 | 98 / 78 |
| [Number With The Given Amount Of Divisors](number-theory/primes/number-with-the-given-amount-of-divisors/main.tz) | [27/E](https://codeforces.com/problemset/problem/27/E) | 2000 | brute force, dp, number theory | 22 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [ICPC Square](number-theory/primes/icpc-square/main.tz) | [2045/B](https://codeforces.com/problemset/problem/2045/B) | 2000 | math, number theory | 69 | 4 / 4.1 | 4 / 4.2 | 7 / 5.4 | 37 / 56 | 5 / 3.9 | 5 / 4.2 | 3 / 2.1 | 3 / 0.4 |
| [The Holmes Children](number-theory/primes/the-holmes-children/main.tz) | [776/E](https://codeforces.com/problemset/problem/776/E) | 2100 | math, number theory | 103 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 38 / 56 | 5 / 3.9 | 5 / 4.2 | 2 / 2.2 | 2 / 0.3 |
| [Double Happiness](number-theory/primes/double-happiness/main.tz) | [113/C](https://codeforces.com/problemset/problem/113/C) | 2200 | brute force, math, number theory | 61 | 81 / 4.5 | 71 / 4.2 | 75 / 5.7 | 385 / 64 | 69 / 3.9 | 107 / 4.2 | 95 / 2.4 | 137 / 0.6 |
| [Power Board](number-theory/primes/power-board/main.tz) | [1646/E](https://codeforces.com/problemset/problem/1646/E) | 2200 | brute force, dp, math, number theory | 144 | 21 / 23 | 14 / 22 | 21 / 24 | 134 / 208 | 18 / 5.8 | 12 / 23 | 18 / 20 | 16 / 18 |
| [Madoka and The Best University](number-theory/primes/madoka-and-the-best-university/main.tz) | [1717/E](https://codeforces.com/problemset/problem/1717/E) | 2200 | math, number theory | 17 | 15 / 5.5 | 14 / 4.7 | 17 / 6.3 | 87 / 59 | 18 / 4.2 | 14 / 5.6 | 12 / 2.7 | 13 / 1.0 |
| [Divisibility Rules](number-theory/primes/divisibility-rules/main.tz) | [180/B](https://codeforces.com/problemset/problem/180/B) | 2300 | math, number theory | 106 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Coprime Arrays](number-theory/primes/coprime-arrays/main.tz) | [915/G](https://codeforces.com/problemset/problem/915/G) | 2300 | math, number theory | 55 | 57 / 53 | 51 / 54 | 61 / 61 | 244 / 185 | 46 / 52 | 47 / 51 | 82 / 51 | 89 / 49 |
| [Numbers](number-theory/primes/numbers/main.tz) | [83/D](https://codeforces.com/problemset/problem/83/D) | 2400 | dp, math, number theory | 117 | 6 / 4.1 | 6 / 4.2 | 7 / 5.4 | 34 / 56 | 6 / 3.9 | 6 / 4.2 | 4 / 2.1 | 4 / 0.3 |
| [The Neutral Zone](number-theory/primes/the-neutral-zone/main.tz) | [1017/F](https://codeforces.com/problemset/problem/1017/F) | 2500 | brute force, math | 18 | 14 / 5.0 | 11 / 4.5 | 13 / 7.1 | 62 / 63 | 11 / 4.2 | 10 / 4.6 | 9 / 2.3 | 8 / 1.0 |
| [Rotatable Number](number-theory/primes/rotatable-number/main.tz) | [303/D](https://codeforces.com/problemset/problem/303/D) | 2600 | math, number theory | 57 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Superhero's Job](number-theory/primes/superheros-job/main.tz) | [541/D](https://codeforces.com/problemset/problem/541/D) | 2600 | - | 84 | 29 / 14 | 28 / 6.6 | 36 / 10 | 160 / 75 | 32 / 5.2 | 30 / 6.1 | 30 / 3.6 | 31 / 2.5 |
| [X-mouse in the Campus](number-theory/primes/x-mouse-in-the-campus/main.tz) | [1027/G](https://codeforces.com/problemset/problem/1027/G) | 2600 | bitmasks, math, number theory | 143 | 17 / 4.1 | 17 / 4.2 | 18 / 5.5 | 167 / 57 | 17 / 3.9 | 17 / 4.3 | 15 / 2.2 | 21 / 0.4 |

### Graphs: graphs

Folder `graphs/graphs`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [King Escape](graphs/graphs/king-escape/main.tz) | [1033/A](https://codeforces.com/problemset/problem/1033/A) | 1000 | dfs and similar, graphs, implementation | 42 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Friends](graphs/graphs/friends/main.tz) | [94/B](https://codeforces.com/problemset/problem/94/B) | 1300 | graphs, implementation, math | 85 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Vasya and Isolated Vertices](graphs/graphs/vasya-and-isolated-vertices/main.tz) | [1065/B](https://codeforces.com/problemset/problem/1065/B) | 1300 | constructive algorithms, graphs | 23 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Strongly Connected City](graphs/graphs/strongly-connected-city/main.tz) | [475/B](https://codeforces.com/problemset/problem/475/B) | 1400 | brute force, dfs and similar, graphs, implementation | 81 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Two Buttons](graphs/graphs/two-buttons/main.tz) | [520/B](https://codeforces.com/problemset/problem/520/B) | 1400 | dfs and similar, graphs, greedy, implementation, math, shortest paths | 51 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Searching for Graph](graphs/graphs/searching-for-graph/main.tz) | [402/C](https://codeforces.com/problemset/problem/402/C) | 1500 | brute force, constructive algorithms, graphs | 21 | 3 / 4.1 | 5 / 4.2 | 6 / 5.4 | 33 / 58 | 4 / 3.9 | 5 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Arpa's loud Owf and Mehrdad's evil plan](graphs/graphs/arpas-loud-owf-and-mehrdads-evil-plan/main.tz) | [741/A](https://codeforces.com/problemset/problem/741/A) | 1600 | dfs and similar, math | 88 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Anadi and Domino](graphs/graphs/anadi-and-domino/main.tz) | [1210/A](https://codeforces.com/problemset/problem/1210/A) | 1700 | brute force, graphs | 57 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [1-2-3](graphs/graphs/1-2-3/main.tz) | [863/C](https://codeforces.com/problemset/problem/863/C) | 1800 | graphs, implementation | 31 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mahmoud and Ehab and the xor-MST](graphs/graphs/mahmoud-and-ehab-and-the-xor-mst/main.tz) | [959/E](https://codeforces.com/problemset/problem/959/E) | 1900 | bitmasks, dp, graphs, implementation, math | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Tidying Up](graphs/graphs/tidying-up/main.tz) | [316/C1](https://codeforces.com/problemset/problem/316/C1) | 2200 | flows | 23 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Three Pieces](graphs/graphs/three-pieces/main.tz) | [1065/D](https://codeforces.com/problemset/problem/1065/D) | 2200 | dfs and similar, dp, shortest paths | 98 | 19 / 4.8 | 12 / 4.5 | 14 / 6.3 | 54 / 60 | 13 / 4.2 | 16 / 4.7 | 9 / 2.7 | 10 / 1.0 |
| [Water Level](graphs/graphs/water-level/main.tz) | [1461/E](https://codeforces.com/problemset/problem/1461/E) | 2200 | brute force, graphs, greedy, implementation, math | 98 | 8 / 11 | 9 / 4.9 | 8 / 6.4 | 130 / 66 | 9 / 3.9 | 9 / 4.9 | 6 / 2.8 | 5 / 1.2 |
| [Star MST](graphs/graphs/star-mst/main.tz) | [1657/E](https://codeforces.com/problemset/problem/1657/E) | 2200 | combinatorics, dp, graph matchings, math | 90 | 210 / 4.9 | 77 / 4.7 | 121 / 56 | 968 / 86 | 175 / 4.9 | 131 / 4.8 | 78 / 2.7 | 84 / 1.0 |
| [Node Pairs](graphs/graphs/node-pairs/main.tz) | [1763/E](https://codeforces.com/problemset/problem/1763/E) | 2200 | dp, graphs, math, number theory | 65 | 68 / 6.9 | 58 / 6.7 | 65 / 12 | 122 / 62 | 59 / 7.2 | 68 / 6.8 | 68 / 3.6 | 71 / 2.1 |
| [Interesting Graph and Apples](graphs/graphs/interesting-graph-and-apples/main.tz) | [9/E](https://codeforces.com/problemset/problem/9/E) | 2300 | dfs and similar, dsu, graphs | 66 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Evacuation](graphs/graphs/evacuation/main.tz) | [78/E](https://codeforces.com/problemset/problem/78/E) | 2300 | flows, graphs, shortest paths | 71 | 5 / 4.3 | 5 / 4.2 | 6 / 7.7 | 37 / 58 | 5 / 3.9 | 4 / 4.3 | 2 / 2.3 | 2 / 0.5 |
| [Anti-Palindromize](graphs/graphs/anti-palindromize/main.tz) | [884/F](https://codeforces.com/problemset/problem/884/F) | 2500 | flows, graphs, greedy | 122 | 4 / 4.3 | 4 / 4.2 | 5 / 6.0 | 40 / 61 | 4 / 3.9 | 4 / 4.3 | 1 / 2.3 | 1 / 0.5 |
| [Gang Up](graphs/graphs/gang-up/main.tz) | [1187/G](https://codeforces.com/problemset/problem/1187/G) | 2500 | flows, graphs | 56 | 20 / 6.5 | 11 / 5.4 | 18 / 11 | 66 / 69 | 17 / 5.7 | 16 / 6.1 | 8 / 3.3 | 9 / 2.0 |
| [Sports Betting](graphs/graphs/sports-betting/main.tz) | [1556/F](https://codeforces.com/problemset/problem/1556/F) | 2500 | bitmasks, combinatorics, dp, graphs, math, probabilities | 27 | 137 / 6.1 | 117 / 5.6 | 142 / 7.3 | 659 / 60 | 117 / 5.3 | 137 / 5.6 | 141 / 3.8 | 115 / 2.2 |
| [Beads](graphs/graphs/beads/main.tz) | [8/E](https://codeforces.com/problemset/problem/8/E) | 2600 | dp, graphs | 70 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Circling Round Treasures](graphs/graphs/circling-round-treasures/main.tz) | [375/C](https://codeforces.com/problemset/problem/375/C) | 2600 | bitmasks, shortest paths | 142 | 9 / 6.2 | 5 / 4.7 | 8 / 10 | 49 / 67 | 6 / 5.7 | 6 / 6.3 | 3 / 2.7 | 2 / 1.2 |
| [An unavoidable detour for home](graphs/graphs/an-unavoidable-detour-for-home/main.tz) | [814/E](https://codeforces.com/problemset/problem/814/E) | 2600 | combinatorics, dp, graphs, shortest paths | 40 | 4 / 4.5 | 4 / 4.4 | 5 / 6.2 | 34 / 57 | 5 / 4.0 | 4 / 4.3 | 1 / 2.6 | 1 / 0.9 |
| [Singer House](graphs/graphs/singer-house/main.tz) | [823/E](https://codeforces.com/problemset/problem/823/E) | 2800 | combinatorics, dp, graphs | 59 | 13 / 4.2 | 12 / 4.2 | 15 / 7.0 | 327 / 62 | 13 / 3.9 | 13 / 4.3 | 10 / 2.3 | 11 / 2.6 |
| [Strongly Connected Tournament](graphs/graphs/strongly-connected-tournament/main.tz) | [913/F](https://codeforces.com/problemset/problem/913/F) | 2800 | dp, graphs, math, probabilities | 26 | 21 / 4.3 | 11 / 4.2 | 17 / 11 | 130 / 59 | 11 / 3.9 | 11 / 4.2 | 9 / 2.2 | 9 / 0.4 |
| [Shake It!](graphs/graphs/shake-it/main.tz) | [848/D](https://codeforces.com/problemset/problem/848/D) | 2900 | combinatorics, dp, flows, graphs | 50 | 8 / 4.1 | 7 / 4.2 | 9 / 5.6 | 64 / 57 | 7 / 3.9 | 7 / 4.3 | 4 / 2.2 | 5 / 0.4 |
| [Take Metro](graphs/graphs/take-metro/main.tz) | [1056/G](https://codeforces.com/problemset/problem/1056/G) | 2900 | brute force, data structures, graphs | 43 | 33 / 4.9 | 39 / 4.7 | 40 / 7.0 | 156 / 58 | 33 / 4.4 | 34 / 5.5 | 39 / 2.7 | 39 / 1.0 |
| [Graph Coloring (hard version)](graphs/graphs/graph-coloring-hard-version/main.tz) | [1792/F2](https://codeforces.com/problemset/problem/1792/F2) | 2900 | brute force, combinatorics, divide and conquer, dp, fft, graphs | 17 | 502 / 15 | 104 / 12 | 121 / 19 | 707 / 91 | 197 / 11 | 509 / 10 | 96 / 10 | 262 / 11 |
| [Palindromic Hamiltonian Path](graphs/graphs/palindromic-hamiltonian-path/main.tz) | [1569/F](https://codeforces.com/problemset/problem/1569/F) | 3000 | brute force, dfs and similar, dp, graphs, hashing | 122 | 39 / 11 | 34 / 8.2 | 60 / 14 | 180 / 76 | 53 / 12 | 23 / 7.5 | 32 / 5.3 | 20 / 3.2 |
| [Chests and Keys](graphs/graphs/chests-and-keys/main.tz) | [1519/F](https://codeforces.com/problemset/problem/1519/F) | 3200 | bitmasks, brute force, dfs and similar, dp, flows | 113 | 3 / 4.3 | 4 / 4.2 | 4 / 6.4 | 38 / 61 | 4 / 3.9 | 4 / 4.2 | 1 / 2.4 | 1 / 0.5 |
| [Finding satisfactory solutions](graphs/graphs/finding-satisfactory-solutions/main.tz) | [1466/H](https://codeforces.com/problemset/problem/1466/H) | 3300 | combinatorics, dp, graphs, greedy, math | 74 | 13 / 4.3 | 11 / 4.2 | 27 / 5.7 | 123 / 62 | 22 / 3.9 | 24 / 4.2 | 11 / 2.2 | 11 / 0.4 |

### Graphs: trees and search

Folder `graphs/trees-and-search`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [The Way to Home](graphs/trees-and-search/the-way-to-home/main.tz) | [910/A](https://codeforces.com/problemset/problem/910/A) | 800 | dfs and similar, dp, greedy, implementation | 63 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 2.3 |
| [Transformation: from A to B](graphs/trees-and-search/transformation-from-a-to-b/main.tz) | [727/A](https://codeforces.com/problemset/problem/727/A) | 1000 | brute force, dfs and similar, math | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Statues](graphs/trees-and-search/statues/main.tz) | [128/A](https://codeforces.com/problemset/problem/128/A) | 1500 | dfs and similar | 46 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 29 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Undoubtedly Lucky Numbers](graphs/trees-and-search/undoubtedly-lucky-numbers/main.tz) | [244/B](https://codeforces.com/problemset/problem/244/B) | 1600 | bitmasks, brute force, dfs and similar | 35 | 5 / 6.4 | 4 / 5.1 | 6 / 7.1 | 33 / 59 | 7 / 5.3 | 4 / 4.9 | 2 / 3.0 | 1 / 1.2 |
| [k-Tree](graphs/trees-and-search/k-tree/main.tz) | [431/C](https://codeforces.com/problemset/problem/431/C) | 1600 | dp, implementation, trees | 54 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Guess Your Way Out!](graphs/trees-and-search/guess-your-way-out/main.tz) | [507/C](https://codeforces.com/problemset/problem/507/C) | 1700 | implementation, math, trees | 62 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Required Length](graphs/trees-and-search/required-length/main.tz) | [1681/D](https://codeforces.com/problemset/problem/1681/D) | 1700 | brute force, dfs and similar, dp, hashing, shortest paths | 209 | 7 / 6.5 | 7 / 4.8 | 10 / 8.0 | 52 / 66 | 9 / 6.2 | 6 / 5.2 | 4 / 3.0 | 2 / 1.3 |
| [Pairs of Numbers](graphs/trees-and-search/pairs-of-numbers/main.tz) | [134/B](https://codeforces.com/problemset/problem/134/B) | 1900 | brute force, dfs and similar, math, number theory | 49 | 32 / 4.1 | 33 / 4.2 | 38 / 5.4 | 64 / 56 | 33 / 3.9 | 34 / 4.3 | 30 / 2.1 | 35 / 0.4 |
| [Solitaire](graphs/trees-and-search/solitaire/main.tz) | [208/B](https://codeforces.com/problemset/problem/208/B) | 1900 | dfs and similar, dp | 49 | 4 / 4.1 | 30 / 30 | 49 / 45 | 34 / 55 | 116 / 23 | 17 / 21 | 20 / 27 | 9 / 18 |
| [New Year and Fireworks](graphs/trees-and-search/new-year-and-fireworks/main.tz) | [750/D](https://codeforces.com/problemset/problem/750/D) | 1900 | brute force, data structures, dfs and similar, dp, implementation | 38 | 43 / 11 | 54 / 10 | 106 / 24 | 94 / 72 | 171 / 11 | 33 / 10 | 41 / 9.8 | 21 / 7.0 |
| [Reverse](graphs/trees-and-search/reverse/main.tz) | [1618/F](https://codeforces.com/problemset/problem/1618/F) | 2000 | bitmasks, constructive algorithms, dfs and similar, implementation, math, strings | 86 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Greg and Friends](graphs/trees-and-search/greg-and-friends/program.tz) | [295/C](https://codeforces.com/problemset/problem/295/C) | 2100 | graphs | 44 | 21 / 4.5 | 28 / 4.4 | 19 / 9.7 | 50 / 60 | 14 / 3.9 | 16 / 4.3 | 17 / 2.4 | 10 / 0.8 |
| [Frog Jumping](graphs/trees-and-search/frog-jumping/main.tz) | [1146/D](https://codeforces.com/problemset/problem/1146/D) | 2100 | dfs and similar, math, number theory | 74 | 4 / 4.8 | 6 / 4.2 | 5 / 5.5 | 48 / 60 | 5 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Neko and Aki's Prank](graphs/trees-and-search/neko-and-akis-prank/main.tz) | [1152/D](https://codeforces.com/problemset/problem/1152/D) | 2100 | dp, greedy, trees | 38 | 7 / 4.1 | 6 / 4.2 | 9 / 11 | 48 / 57 | 6 / 3.9 | 7 / 4.2 | 3 / 2.2 | 3 / 0.3 |
| [Divisor Tree](graphs/trees-and-search/divisor-tree/main.tz) | [337/E](https://codeforces.com/problemset/problem/337/E) | 2200 | brute force, number theory, trees | 41 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 37 / 57 | 5 / 3.9 | 5 / 4.3 | 2 / 2.2 | 3 / 0.3 |
| [Divisors](graphs/trees-and-search/divisors/main.tz) | [448/E](https://codeforces.com/problemset/problem/448/E) | 2200 | brute force, dfs and similar, implementation, number theory | 32 | 5 / 4.9 | 5 / 4.3 | 6 / 5.8 | 37 / 57 | 5 / 3.9 | 5 / 4.2 | 2 / 2.3 | 2 / 0.7 |
| [Guess the Tree](graphs/trees-and-search/guess-the-tree/program.tz) | [429/C](https://codeforces.com/problemset/problem/429/C) | 2300 | trees | 25 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Knapsack](graphs/trees-and-search/knapsack/main.tz) | [1132/E](https://codeforces.com/problemset/problem/1132/E) | 2300 | dfs and similar, dp, greedy | 91 | 10 / 4.2 | 10 / 4.2 | 12 / 5.9 | 83 / 62 | 11 / 3.9 | 11 / 4.2 | 8 / 2.3 | 5 / 0.4 |
| [Sasha and Interesting Fact from Graph Theory](graphs/trees-and-search/sasha-and-interesting-fact-from-graph-theory/main.tz) | [1109/D](https://codeforces.com/problemset/problem/1109/D) | 2400 | brute force, combinatorics, dp, math, trees | 30 | 40 / 41 | 31 / 35 | 41 / 69 | 255 / 127 | 31 / 39 | 29 / 36 | 25 / 33 | 26 / 32 |
| [Balanced Binary Search Trees](graphs/trees-and-search/balanced-binary-search-trees/main.tz) | [1237/E](https://codeforces.com/problemset/problem/1237/E) | 2400 | dp, math | 84 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Divisors and Table](graphs/trees-and-search/divisors-and-table/main.tz) | [1792/E](https://codeforces.com/problemset/problem/1792/E) | 2400 | brute force, dfs and similar, dp, number theory | 62 | 38 / 6.1 | 32 / 5.9 | 34 / 12 | 249 / 226 | 39 / 6.8 | 35 / 6.4 | 26 / 3.7 | 22 / 2.1 |
| [Genetic engineering](graphs/trees-and-search/genetic-engineering/main.tz) | [86/C](https://codeforces.com/problemset/problem/86/C) | 2500 | dp, string suffix structures, trees | 95 | 7 / 4.2 | 5 / 4.2 | 10 / 11 | 46 / 58 | 5 / 3.9 | 8 / 4.3 | 3 / 2.2 | 3 / 0.4 |
| [Multiset of Strings](graphs/trees-and-search/multiset-of-strings/main.tz) | [1709/F](https://codeforces.com/problemset/problem/1709/F) | 2500 | bitmasks, brute force, dp, fft, flows, graphs, math, meet-in-the-middle, trees | 33 | 1744 / 28 | 337 / 22 | 377 / 45 | 2394 / 194 | 639 / 24 | 1684 / 22 | 331 / 20 | 887 / 21 |
| [Ksenia and Combinatorics](graphs/trees-and-search/ksenia-and-combinatorics/main.tz) | [382/E](https://codeforces.com/problemset/problem/382/E) | 2600 | combinatorics, dp | 66 | 4 / 4.1 | 4 / 4.2 | 5 / 6.6 | 36 / 58 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mathematics Curriculum](graphs/trees-and-search/mathematics-curriculum/main.tz) | [1580/B](https://codeforces.com/problemset/problem/1580/B) | 2600 | brute force, combinatorics, dp, trees | 46 | 52 / 4.3 | 47 / 4.2 | 52 / 8.1 | 343 / 59 | 46 / 3.9 | 48 / 4.3 | 43 / 2.3 | 53 / 0.4 |
| [Tree Sum](graphs/trees-and-search/tree-sum/main.tz) | [1762/E](https://codeforces.com/problemset/problem/1762/E) | 2600 | combinatorics, math, trees | 25 | 30 / 18 | 31 / 15 | 45 / 29 | 347 / 85 | 33 / 20 | 29 / 16 | 33 / 14 | 43 / 13 |
| [Uniformly Branched Trees](graphs/trees-and-search/uniformly-branched-trees/main.tz) | [724/F](https://codeforces.com/problemset/problem/724/F) | 2700 | combinatorics, dp, trees | 52 | 5 / 4.2 | 16 / 4.2 | 19 / 5.6 | 47 / 57 | 16 / 3.9 | 19 / 4.3 | 15 / 2.3 | 22 / 0.4 |
| [Bracket Insertion](graphs/trees-and-search/bracket-insertion/main.tz) | [1781/F](https://codeforces.com/problemset/problem/1781/F) | 2700 | combinatorics, dp, math, trees | 28 | 355 / 8.0 | 157 / 7.9 | 191 / 11 | 1510 / 66 | 133 / 7.6 | 153 / 8.2 | 162 / 6.1 | 213 / 9.8 |
| [Mashtali and Hagh Trees](graphs/trees-and-search/mashtali-and-hagh-trees/main.tz) | [1528/E](https://codeforces.com/problemset/problem/1528/E) | 2900 | combinatorics, dp, trees | 21 | 23 / 25 | 18 / 20 | 24 / 37 | 133 / 109 | 20 / 21 | 18 / 20 | 12 / 17 | 12 / 17 |
| [Equal Trees](graphs/trees-and-search/equal-trees/main.tz) | [1958/I](https://codeforces.com/problemset/problem/1958/I) | 3100 | *special, graphs, meet-in-the-middle | 64 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 31 / 56 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [New Year and Binary Tree Paths](graphs/trees-and-search/new-year-and-binary-tree-paths/main.tz) | [750/G](https://codeforces.com/problemset/problem/750/G) | 3200 | bitmasks, brute force, combinatorics, dp | 44 | 165 / 4.1 | 154 / 4.4 | 213 / 46 | 557 / 59 | 186 / 4.0 | 96 / 4.2 | 137 / 2.3 | 126 / 0.4 |
| [Ember and Storm's Tree Game](graphs/trees-and-search/ember-and-storms-tree-game/main.tz) | [914/H](https://codeforces.com/problemset/problem/914/H) | 3400 | combinatorics, dp, games, trees | 108 | 22 / 4.7 | 18 / 4.5 | 20 / 6.2 | 138 / 59 | 18 / 4.2 | 18 / 4.7 | 15 / 2.5 | 18 / 1.0 |
| [Two Sorts](graphs/trees-and-search/two-sorts/main.tz) | [1601/F](https://codeforces.com/problemset/problem/1601/F) | 3400 | binary search, dfs and similar, math, meet-in-the-middle | 121 | 439 / 27 | 131 / 11 | 256 / 37 | 4883 / 388 | 235 / 15 | 226 / 20 | 140 / 9.8 | 184 / 8.3 |

### Brute force

Folder `brute-force`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Ball Game](brute-force/ball-game/main.tz) | [46/A](https://codeforces.com/problemset/problem/46/A) | 800 | brute force, implementation | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Panoramix's Prediction](brute-force/panoramixs-prediction/main.tz) | [80/A](https://codeforces.com/problemset/problem/80/A) | 800 | brute force | 45 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Insomnia cure](brute-force/insomnia-cure/main.tz) | [148/A](https://codeforces.com/problemset/problem/148/A) | 800 | constructive algorithms, implementation, math | 40 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [System of Equations](brute-force/system-of-equations/main.tz) | [214/A](https://codeforces.com/problemset/problem/214/A) | 800 | brute force | 54 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Games](brute-force/games/main.tz) | [268/A](https://codeforces.com/problemset/problem/268/A) | 800 | brute force | 31 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Beautiful Year](brute-force/beautiful-year/main.tz) | [271/A](https://codeforces.com/problemset/problem/271/A) | 800 | brute force | 27 | 4 / 4.1 | 4 / 4.3 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Cakeminator](brute-force/cakeminator/main.tz) | [330/A](https://codeforces.com/problemset/problem/330/A) | 800 | brute force, implementation | 42 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Playing with Dice](brute-force/playing-with-dice/main.tz) | [378/A](https://codeforces.com/problemset/problem/378/A) | 800 | brute force | 38 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Buy a Shovel](brute-force/buy-a-shovel/main.tz) | [732/A](https://codeforces.com/problemset/problem/732/A) | 800 | brute force, constructive algorithms, implementation, math | 54 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Buying A House](brute-force/buying-a-house/main.tz) | [796/A](https://codeforces.com/problemset/problem/796/A) | 800 | brute force, implementation | 58 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Vladik and Courtesy](brute-force/vladik-and-courtesy/main.tz) | [811/A](https://codeforces.com/problemset/problem/811/A) | 800 | brute force, implementation | 42 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Fraction](brute-force/fraction/main.tz) | [854/A](https://codeforces.com/problemset/problem/854/A) | 800 | brute force, constructive algorithms, math | 26 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [New Year and Counting Cards](brute-force/new-year-and-counting-cards/main.tz) | [908/A](https://codeforces.com/problemset/problem/908/A) | 800 | brute force, implementation | 38 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Eleven](brute-force/eleven/main.tz) | [918/A](https://codeforces.com/problemset/problem/918/A) | 800 | brute force, implementation | 18 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Fafa and his Company](brute-force/fafa-and-his-company/main.tz) | [935/A](https://codeforces.com/problemset/problem/935/A) | 800 | brute force, implementation | 33 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mishka and Contest](brute-force/mishka-and-contest/main.tz) | [999/A](https://codeforces.com/problemset/problem/999/A) | 800 | brute force, implementation | 48 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Phone Numbers](brute-force/phone-numbers/main.tz) | [1060/A](https://codeforces.com/problemset/problem/1060/A) | 800 | brute force | 99 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Gennady and a Card Game](brute-force/gennady-and-a-card-game/main.tz) | [1097/A](https://codeforces.com/problemset/problem/1097/A) | 800 | brute force, implementation | 28 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Tokitsukaze and Enhancement](brute-force/tokitsukaze-and-enhancement/main.tz) | [1191/A](https://codeforces.com/problemset/problem/1191/A) | 800 | brute force | 21 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Distinct Digits](brute-force/distinct-digits/main.tz) | [1228/A](https://codeforces.com/problemset/problem/1228/A) | 800 | brute force, implementation | 19 | 8 / 4.1 | 4 / 4.3 | 4 / 5.4 | 35 / 60 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Dawid and Bags of Candies](brute-force/dawid-and-bags-of-candies/main.tz) | [1230/A](https://codeforces.com/problemset/problem/1230/A) | 800 | brute force, implementation | 70 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Generous Kefa](brute-force/generous-kefa/main.tz) | [841/A](https://codeforces.com/problemset/problem/841/A) | 900 | brute force, implementation | 114 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Quasi-palindrome](brute-force/quasi-palindrome/main.tz) | [863/A](https://codeforces.com/problemset/problem/863/A) | 900 | brute force, implementation | 44 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Search for Pretty Integers](brute-force/search-for-pretty-integers/main.tz) | [870/A](https://codeforces.com/problemset/problem/870/A) | 900 | brute force, implementation | 52 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Lucky Sum of Digits](brute-force/lucky-sum-of-digits/main.tz) | [109/A](https://codeforces.com/problemset/problem/109/A) | 1000 | brute force, implementation | 39 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Substring](brute-force/lucky-substring/main.tz) | [122/B](https://codeforces.com/problemset/problem/122/B) | 1000 | brute force, implementation | 42 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Tavas and Nafas](brute-force/tavas-and-nafas/main.tz) | [535/A](https://codeforces.com/problemset/problem/535/A) | 1000 | brute force, implementation | 100 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Raising Bacteria](brute-force/raising-bacteria/main.tz) | [579/A](https://codeforces.com/problemset/problem/579/A) | 1000 | bitmasks | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Robot Sequence](brute-force/robot-sequence/main.tz) | [626/A](https://codeforces.com/problemset/problem/626/A) | 1000 | brute force, implementation | 25 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Karen and Morning](brute-force/karen-and-morning/main.tz) | [816/A](https://codeforces.com/problemset/problem/816/A) | 1000 | brute force, implementation | 160 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [ACM ICPC](brute-force/acm-icpc/main.tz) | [886/A](https://codeforces.com/problemset/problem/886/A) | 1000 | brute force | 53 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Beautiful Divisors](brute-force/beautiful-divisors/main.tz) | [893/B](https://codeforces.com/problemset/problem/893/B) | 1000 | brute force, implementation | 49 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [The Fair Nut and Elevator](brute-force/the-fair-nut-and-elevator/main.tz) | [1084/A](https://codeforces.com/problemset/problem/1084/A) | 1000 | brute force, implementation | 33 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Easy As ABC](brute-force/easy-as-abc/main.tz) | [1906/A](https://codeforces.com/problemset/problem/1906/A) | 1000 | brute force | 55 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Heads or Tails](brute-force/heads-or-tails/main.tz) | [242/A](https://codeforces.com/problemset/problem/242/A) | 1100 | brute force, implementation | 18 | 3 / 4.2 | 5 / 4.2 | 6 / 5.5 | 29 / 55 | 4 / 3.9 | 5 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Little Elephant and Magic Square](brute-force/little-elephant-and-magic-square/main.tz) | [259/B](https://codeforces.com/problemset/problem/259/B) | 1100 | brute force, implementation | 24 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [IQ Test](brute-force/iq-test-287-a/main.tz) | [287/A](https://codeforces.com/problemset/problem/287/A) | 1100 | brute force, implementation | 30 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Kitahara Haruki's Gift](brute-force/kitahara-harukis-gift/main.tz) | [433/A](https://codeforces.com/problemset/problem/433/A) | 1100 | brute force, implementation | 50 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Giga Tower](brute-force/giga-tower/main.tz) | [488/A](https://codeforces.com/problemset/problem/488/A) | 1100 | brute force | 35 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Two Bases](brute-force/two-bases/main.tz) | [602/A](https://codeforces.com/problemset/problem/602/A) | 1100 | brute force, implementation | 118 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 2.2 |
| [Orchestra](brute-force/orchestra/main.tz) | [635/A](https://codeforces.com/problemset/problem/635/A) | 1100 | brute force, implementation | 22 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Ilya and tic-tac-toe game](brute-force/ilya-and-tic-tac-toe-game/main.tz) | [754/B](https://codeforces.com/problemset/problem/754/B) | 1100 | brute force, implementation | 95 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Carrot Cakes](brute-force/carrot-cakes/main.tz) | [799/A](https://codeforces.com/problemset/problem/799/A) | 1100 | brute force, implementation | 93 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Vicious Keyboard](brute-force/vicious-keyboard/main.tz) | [801/A](https://codeforces.com/problemset/problem/801/A) | 1100 | brute force | 63 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Mancala](brute-force/mancala/main.tz) | [975/B](https://codeforces.com/problemset/problem/975/B) | 1100 | brute force, implementation | 26 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Chord](brute-force/chord/main.tz) | [88/A](https://codeforces.com/problemset/problem/88/A) | 1200 | brute force, implementation | 75 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Two Problems](brute-force/two-problems/main.tz) | [203/A](https://codeforces.com/problemset/problem/203/A) | 1200 | brute force, implementation | 51 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Shower Line](brute-force/shower-line/main.tz) | [431/B](https://codeforces.com/problemset/problem/431/B) | 1200 | brute force, implementation | 31 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Tokitsukaze and Mahjong](brute-force/tokitsukaze-and-mahjong/main.tz) | [1191/B](https://codeforces.com/problemset/problem/1191/B) | 1200 | brute force, implementation | 213 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [IQ test](brute-force/iq-test/main.tz) | [25/A](https://codeforces.com/problemset/problem/25/A) | 1300 | brute force | 32 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lucky Mask](brute-force/lucky-mask/main.tz) | [146/B](https://codeforces.com/problemset/problem/146/B) | 1300 | brute force, implementation | 43 | 10 / 4.1 | 7 / 4.2 | 5 / 5.4 | 39 / 62 | 4 / 3.9 | 4 / 4.2 | 3 / 2.2 | 2 / 0.3 |
| [Calendar](brute-force/calendar/main.tz) | [304/B](https://codeforces.com/problemset/problem/304/B) | 1300 | brute force, implementation | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [King of Thieves](brute-force/king-of-thieves/main.tz) | [526/A](https://codeforces.com/problemset/problem/526/A) | 1300 | brute force, implementation | 65 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [New Year and Old Property](brute-force/new-year-and-old-property/main.tz) | [611/B](https://codeforces.com/problemset/problem/611/B) | 1300 | bitmasks, brute force, implementation | 103 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Economy Game](brute-force/economy-game/main.tz) | [681/B](https://codeforces.com/problemset/problem/681/B) | 1300 | brute force | 63 | 5 / 4.1 | 3 / 4.2 | 6 / 5.4 | 30 / 55 | 5 / 3.9 | 5 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Alyona and copybooks](brute-force/alyona-and-copybooks/main.tz) | [740/A](https://codeforces.com/problemset/problem/740/A) | 1300 | brute force, implementation | 89 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [T-Shirt Hunt](brute-force/t-shirt-hunt/main.tz) | [807/B](https://codeforces.com/problemset/problem/807/B) | 1300 | brute force, implementation | 48 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Cubes for Masha](brute-force/cubes-for-masha/main.tz) | [887/B](https://codeforces.com/problemset/problem/887/B) | 1300 | brute force, implementation | 96 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Chtholly's request](brute-force/chthollys-request/main.tz) | [897/B](https://codeforces.com/problemset/problem/897/B) | 1300 | brute force | 26 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Magic Forest](brute-force/magic-forest/main.tz) | [922/B](https://codeforces.com/problemset/problem/922/B) | 1300 | brute force | 44 | 5 / 4.1 | 5 / 4.2 | 6 / 5.4 | 33 / 55 | 6 / 3.9 | 5 / 4.2 | 3 / 2.1 | 2 / 0.4 |
| [Robot Bicorn Attack](brute-force/robot-bicorn-attack/main.tz) | [175/A](https://codeforces.com/problemset/problem/175/A) | 1400 | brute force, implementation | 134 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Permutations](brute-force/permutations-513-b1/main.tz) | [513/B1](https://codeforces.com/problemset/problem/513/B1) | 1400 | brute force | 19 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Cutting Banner](brute-force/cutting-banner/main.tz) | [537/A](https://codeforces.com/problemset/problem/537/A) | 1400 | brute force, implementation | 55 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Preparing Olympiad](brute-force/preparing-olympiad/main.tz) | [550/B](https://codeforces.com/problemset/problem/550/B) | 1400 | bitmasks, brute force | 30 | 5 / 4.1 | 7 / 4.2 | 6 / 5.5 | 39 / 57 | 5 / 3.9 | 5 / 4.3 | 3 / 2.2 | 2 / 0.4 |
| [Link/Cut Tree](brute-force/link-cut-tree/main.tz) | [614/A](https://codeforces.com/problemset/problem/614/A) | 1500 | brute force, implementation | 44 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Curriculum Vitae](brute-force/curriculum-vitae/main.tz) | [846/A](https://codeforces.com/problemset/problem/846/A) | 1500 | brute force, implementation | 18 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Solution for Cube](brute-force/solution-for-cube/main.tz) | [887/C](https://codeforces.com/problemset/problem/887/C) | 1500 | brute force, implementation | 48 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Equalizing by Division (easy version)](brute-force/equalizing-by-division-easy-version/main.tz) | [1213/D1](https://codeforces.com/problemset/problem/1213/D1) | 1500 | brute force, implementation | 29 | 3 / 4.1 | 4 / 4.4 | 5 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Smallest number](brute-force/smallest-number/main.tz) | [55/B](https://codeforces.com/problemset/problem/55/B) | 1600 | brute force | 60 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Perfect Pair](brute-force/perfect-pair/main.tz) | [317/A](https://codeforces.com/problemset/problem/317/A) | 1600 | brute force | 70 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Five-In-a-Row](brute-force/five-in-a-row/main.tz) | [825/B](https://codeforces.com/problemset/problem/825/B) | 1600 | brute force, implementation | 156 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 56 | 3 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Bulls and Cows](brute-force/bulls-and-cows/main.tz) | [63/C](https://codeforces.com/problemset/problem/63/C) | 1700 | brute force, implementation | 59 | 5 / 4.7 | 5 / 4.3 | 5 / 5.7 | 34 / 60 | 5 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Help Victoria the Wise](brute-force/help-victoria-the-wise/main.tz) | [98/A](https://codeforces.com/problemset/problem/98/A) | 1700 | brute force, implementation | 48 | 4 / 4.2 | 4 / 4.4 | 5 / 5.6 | 31 / 57 | 3 / 3.9 | 4 / 4.2 | 1 / 2.3 | 1 / 0.4 |
| [Borya and Hanabi](brute-force/borya-and-hanabi/main.tz) | [442/A](https://codeforces.com/problemset/problem/442/A) | 1700 | bitmasks, brute force, implementation | 54 | 5 / 4.1 | 4 / 4.3 | 6 / 5.9 | 31 / 57 | 5 / 3.9 | 4 / 4.3 | 2 / 2.2 | 1 / 0.4 |
| [Football Championship](brute-force/football-championship/main.tz) | [200/C](https://codeforces.com/problemset/problem/200/C) | 1800 | brute force, implementation | 54 | 4 / 4.1 | 5 / 4.2 | 5 / 6.1 | 31 / 57 | 5 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [One-Based Arithmetic](brute-force/one-based-arithmetic/main.tz) | [1212/F](https://codeforces.com/problemset/problem/1212/F) | 1800 | *special, brute force | 61 | 5 / 4.1 | 4 / 4.2 | 5 / 5.4 | 33 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Open Communication](brute-force/open-communication/main.tz) | [993/B](https://codeforces.com/problemset/problem/993/B) | 1900 | bitmasks, brute force | 52 | 3 / 4.1 | 4 / 4.3 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Twisted Circuit](brute-force/twisted-circuit/main.tz) | [784/E](https://codeforces.com/problemset/problem/784/E) | 2000 | *special, brute force, implementation | 16 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Crosses](brute-force/crosses/main.tz) | [215/C](https://codeforces.com/problemset/problem/215/C) | 2100 | brute force, implementation | 61 | 13 / 4.1 | 14 / 4.2 | 16 / 5.5 | 39 / 55 | 13 / 3.9 | 13 / 4.2 | 10 / 2.1 | 12 / 0.3 |
| [Synchrophasotron](brute-force/synchrophasotron/main.tz) | [68/C](https://codeforces.com/problemset/problem/68/C) | 2200 | brute force | 82 | 8 / 4.8 | 9 / 4.6 | 14 / 7.0 | 47 / 60 | 10 / 4.6 | 8 / 4.8 | 6 / 2.8 | 4 / 1.2 |
| [Lift and Throw](brute-force/lift-and-throw/main.tz) | [105/E](https://codeforces.com/problemset/problem/105/E) | 2500 | brute force | 82 | 57 / 132 | 18 / 6.8 | 36 / 9.8 | 156 / 190 | 33 / 131 | 33 / 132 | 16 / 5.1 | 14 / 3.4 |

### Strings

Folder `strings`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Borze](strings/borze/main.tz) | [32/B](https://codeforces.com/problemset/problem/32/B) | 800 | expression parsing, implementation | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Translation](strings/translation/main.tz) | [41/A](https://codeforces.com/problemset/problem/41/A) | 800 | implementation, strings | 46 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Word](strings/word/main.tz) | [59/A](https://codeforces.com/problemset/problem/59/A) | 800 | implementation, strings | 30 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Petya and Strings](strings/petya-and-strings/main.tz) | [112/A](https://codeforces.com/problemset/problem/112/A) | 800 | implementation, strings | 53 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Amusing Joke](strings/amusing-joke/main.tz) | [141/A](https://codeforces.com/problemset/problem/141/A) | 800 | implementation, sortings, strings | 54 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [LLPS](strings/llps/main.tz) | [202/A](https://codeforces.com/problemset/problem/202/A) | 800 | binary search, bitmasks, brute force, greedy, implementation, strings | 54 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Boy or Girl](strings/boy-or-girl/main.tz) | [236/A](https://codeforces.com/problemset/problem/236/A) | 800 | brute force, implementation, strings | 85 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Queue at the School](strings/queue-at-the-school/main.tz) | [266/B](https://codeforces.com/problemset/problem/266/B) | 800 | constructive algorithms, graph matchings, implementation, shortest paths | 44 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Helpful Maths](strings/helpful-maths/main.tz) | [339/A](https://codeforces.com/problemset/problem/339/A) | 800 | greedy, implementation, sortings, strings | 21 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.8 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Pangram](strings/pangram/main.tz) | [520/A](https://codeforces.com/problemset/problem/520/A) | 800 | implementation, strings | 59 | 4 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Night at the Museum](strings/night-at-the-museum/main.tz) | [731/A](https://codeforces.com/problemset/problem/731/A) | 800 | implementation, strings | 44 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Ostap and Grasshopper](strings/ostap-and-grasshopper/main.tz) | [735/A](https://codeforces.com/problemset/problem/735/A) | 800 | implementation, strings | 83 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Right-Left Cipher](strings/right-left-cipher/main.tz) | [1085/A](https://codeforces.com/problemset/problem/1085/A) | 800 | implementation, strings | 15 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Love "A"](strings/love-a/main.tz) | [1146/A](https://codeforces.com/problemset/problem/1146/A) | 800 | implementation, strings | 19 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Restoring Password](strings/restoring-password/main.tz) | [94/A](https://codeforces.com/problemset/problem/94/A) | 900 | implementation, strings | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Football](strings/football/main.tz) | [96/A](https://codeforces.com/problemset/problem/96/A) | 900 | implementation, strings | 44 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Dubstep](strings/dubstep/main.tz) | [208/A](https://codeforces.com/problemset/problem/208/A) | 900 | strings | 71 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Kyoya and Photobooks](strings/kyoya-and-photobooks/main.tz) | [554/A](https://codeforces.com/problemset/problem/554/A) | 900 | brute force, math, strings | 33 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Interview with Oleg](strings/interview-with-oleg/main.tz) | [729/A](https://codeforces.com/problemset/problem/729/A) | 900 | implementation, strings | 48 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Hongcow Learns the Cyclic Shift](strings/hongcow-learns-the-cyclic-shift/main.tz) | [745/A](https://codeforces.com/problemset/problem/745/A) | 900 | implementation, strings | 28 | 3 / 4.1 | 4 / 4.3 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Bark to Unlock](strings/bark-to-unlock/main.tz) | [868/A](https://codeforces.com/problemset/problem/868/A) | 900 | brute force, implementation, strings | 90 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Antipalindrome](strings/antipalindrome/main.tz) | [981/A](https://codeforces.com/problemset/problem/981/A) | 900 | brute force, implementation, strings | 133 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [A Blend of Springtime](strings/a-blend-of-springtime/main.tz) | [989/A](https://codeforces.com/problemset/problem/989/A) | 900 | implementation, strings | 37 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Romaji](strings/romaji/main.tz) | [1008/A](https://codeforces.com/problemset/problem/1008/A) | 900 | implementation, strings | 57 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Chat room](strings/chat-room/main.tz) | [58/A](https://codeforces.com/problemset/problem/58/A) | 1000 | greedy, strings | 40 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Palindromic Times](strings/palindromic-times/main.tz) | [108/A](https://codeforces.com/problemset/problem/108/A) | 1000 | implementation, strings | 36 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [String Task](strings/string-task/program.tz) | [118/A](https://codeforces.com/problemset/problem/118/A) | 1000 | implementation | 42 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 28 / 55 | 4 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [cAPS lOCK](strings/caps-lock/main.tz) | [131/A](https://codeforces.com/problemset/problem/131/A) | 1000 | implementation, strings | 56 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 27 / 55 | 3 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Little Elephant and Chess](strings/little-elephant-and-chess/main.tz) | [259/A](https://codeforces.com/problemset/problem/259/A) | 1000 | brute force, strings | 33 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Eevee](strings/eevee/main.tz) | [452/A](https://codeforces.com/problemset/problem/452/A) | 1000 | brute force, implementation, strings | 20 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Mike and palindrome](strings/mike-and-palindrome/main.tz) | [798/A](https://codeforces.com/problemset/problem/798/A) | 1000 | brute force, constructive algorithms, strings | 99 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Polycarp and Letters](strings/polycarp-and-letters/main.tz) | [864/B](https://codeforces.com/problemset/problem/864/B) | 1000 | brute force, implementation, strings | 72 | 4 / 4.1 | 4 / 4.3 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Maxim and Biology](strings/maxim-and-biology/main.tz) | [1151/A](https://codeforces.com/problemset/problem/1151/A) | 1000 | brute force, strings | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Letter](strings/letter/main.tz) | [43/B](https://codeforces.com/problemset/problem/43/B) | 1100 | implementation, strings | 30 | 4 / 4.1 | 4 / 4.3 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Lucky String](strings/lucky-string/main.tz) | [110/B](https://codeforces.com/problemset/problem/110/B) | 1100 | constructive algorithms, strings | 27 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Set of Strings](strings/set-of-strings/main.tz) | [544/A](https://codeforces.com/problemset/problem/544/A) | 1100 | implementation, strings | 33 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Text Document Analysis](strings/text-document-analysis/main.tz) | [723/B](https://codeforces.com/problemset/problem/723/B) | 1100 | expression parsing, implementation, strings | 41 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Code obfuscation](strings/code-obfuscation/main.tz) | [765/B](https://codeforces.com/problemset/problem/765/B) | 1100 | greedy, implementation, strings | 59 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 4 / 3.8 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Alex and broken contest](strings/alex-and-broken-contest/main.tz) | [877/A](https://codeforces.com/problemset/problem/877/A) | 1100 | implementation, strings | 55 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.8 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [You're Given a String...](strings/youre-given-a-string/main.tz) | [23/A](https://codeforces.com/problemset/problem/23/A) | 1200 | brute force, greedy | 45 | 4 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Page Numbers](strings/page-numbers/main.tz) | [34/C](https://codeforces.com/problemset/problem/34/C) | 1300 | expression parsing, implementation, sortings, strings | 26 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Email address](strings/email-address/main.tz) | [41/C](https://codeforces.com/problemset/problem/41/C) | 1300 | expression parsing, implementation | 52 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Petya and Java](strings/petya-and-java/main.tz) | [66/A](https://codeforces.com/problemset/problem/66/A) | 1300 | implementation, strings | 90 | 4 / 4.1 | 4 / 4.2 | 4 / 5.5 | 30 / 55 | 4 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Polo the Penguin and Strings](strings/polo-the-penguin-and-strings/main.tz) | [288/A](https://codeforces.com/problemset/problem/288/A) | 1300 | greedy | 24 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Bear and Compressing](strings/bear-and-compressing/program.tz) | [653/B](https://codeforces.com/problemset/problem/653/B) | 1300 | strings | 32 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Many Equal Substrings](strings/many-equal-substrings/main.tz) | [1029/A](https://codeforces.com/problemset/problem/1029/A) | 1300 | implementation, strings | 78 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Suffix Structures](strings/suffix-structures/main.tz) | [448/B](https://codeforces.com/problemset/problem/448/B) | 1400 | implementation, strings | 36 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 2.2 |
| [Barnicle](strings/barnicle/main.tz) | [697/B](https://codeforces.com/problemset/problem/697/B) | 1400 | brute force, implementation, math, strings | 42 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [String Typing](strings/string-typing/main.tz) | [954/B](https://codeforces.com/problemset/problem/954/B) | 1400 | implementation, strings | 148 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Sysadmin Bob](strings/sysadmin-bob/main.tz) | [31/B](https://codeforces.com/problemset/problem/31/B) | 1500 | greedy, implementation, strings | 76 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.8 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Kolya and Tandem Repeat](strings/kolya-and-tandem-repeat/main.tz) | [443/B](https://codeforces.com/problemset/problem/443/B) | 1500 | brute force, implementation, strings | 34 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 30 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Title](strings/title/main.tz) | [59/C](https://codeforces.com/problemset/problem/59/C) | 1600 | expression parsing | 76 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Remove Adjacent](strings/remove-adjacent/main.tz) | [1321/C](https://codeforces.com/problemset/problem/1321/C) | 1600 | brute force, constructive algorithms, greedy, strings | 47 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Nephren gives a riddle](strings/nephren-gives-a-riddle/program.tz) | [896/A](https://codeforces.com/problemset/problem/896/A) | 1700 | binary search | 36 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 39 / 58 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Jabber ID](strings/jabber-id/main.tz) | [21/A](https://codeforces.com/problemset/problem/21/A) | 1900 | implementation, strings | 98 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Subsequences (hard version)](strings/subsequences-hard-version/main.tz) | [1183/H](https://codeforces.com/problemset/problem/1183/H) | 1900 | dp, strings | 70 | 3 / 4.1 | 4 / 4.3 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Ability To Convert](strings/ability-to-convert/main.tz) | [758/D](https://codeforces.com/problemset/problem/758/D) | 2000 | constructive algorithms, dp, greedy, math, strings | 102 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Subsequences (easy version)](strings/subsequences-easy-version/main.tz) | [1183/E](https://codeforces.com/problemset/problem/1183/E) | 2000 | dp, graphs, implementation, shortest paths | 59 | 6 / 6.2 | 6 / 5.6 | 6 / 7.2 | 34 / 58 | 7 / 5.4 | 6 / 6.0 | 2 / 3.5 | 1 / 2.3 |
| [Subsequences of Length Two](strings/subsequences-of-length-two/main.tz) | [1409/F](https://codeforces.com/problemset/problem/1409/F) | 2100 | dp, strings | 50 | 11 / 4.7 | 10 / 4.4 | 17 / 11 | 69 / 66 | 9 / 4.1 | 17 / 4.7 | 8 / 2.5 | 5 / 1.0 |
| [Fibonacci Suffix](strings/fibonacci-suffix/main.tz) | [1065/G](https://codeforces.com/problemset/problem/1065/G) | 2700 | strings | 186 | 5 / 4.1 | 5 / 4.2 | 6 / 5.5 | 32 / 55 | 4 / 3.9 | 5 / 4.3 | 2 / 2.2 | 1 / 0.4 |
| [Chainword](strings/chainword/main.tz) | [1511/F](https://codeforces.com/problemset/problem/1511/F) | 2700 | brute force, data structures, dp, matrices, string suffix structures, strings | 44 | 55 / 4.5 | 40 / 4.5 | 43 / 9.8 | 890 / 62 | 42 / 4.1 | 43 / 4.4 | 41 / 2.4 | 44 / 0.8 |
| [Majority](strings/majority/main.tz) | [1750/F](https://codeforces.com/problemset/problem/1750/F) | 2700 | combinatorics, dp, math, strings | 23 | 12 / 4.4 | 12 / 4.2 | 13 / 5.7 | 90 / 57 | 12 / 3.9 | 12 / 4.2 | 9 / 2.3 | 10 / 0.5 |
| [Serval and Brain Power](strings/serval-and-brain-power/main.tz) | [1789/F](https://codeforces.com/problemset/problem/1789/F) | 2700 | bitmasks, brute force, dp, greedy, implementation, strings | 279 | 71 / 4.7 | 46 / 4.6 | 79 / 11 | 200 / 59 | 71 / 4.1 | 61 / 4.3 | 45 / 2.3 | 48 / 3.9 |
| [Wrap Around](strings/wrap-around/main.tz) | [1038/F](https://codeforces.com/problemset/problem/1038/F) | 2900 | dp, strings | 131 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mr. Kitayuta's Gift](strings/mr-kitayutas-gift/main.tz) | [506/E](https://codeforces.com/problemset/problem/506/E) | 3000 | combinatorics, dp, matrices, strings | 134 | 28 / 66 | 39 / 67 | 40 / 47 | 139 / 126 | 37 / 67 | 47 / 89 | 33 / 65 | 25 / 76 |
| [Expected Value Again](strings/expected-value-again/main.tz) | [1205/E](https://codeforces.com/problemset/problem/1205/E) | 3100 | combinatorics, strings | 39 | 44 / 35 | 60 / 33 | 62 / 35 | 163 / 134 | 82 / 36 | 57 / 40 | 61 / 28 | 45 / 27 |
| [Permutation Concatenation](strings/permutation-concatenation/main.tz) | [1266/G](https://codeforces.com/problemset/problem/1266/G) | 3300 | string suffix structures | 18 | 19 / 26 | 13 / 19 | 21 / 41 | 125 / 158 | 17 / 23 | 13 / 20 | 8 / 17 | 8 / 17 |

### Games and constructive

Folder `games-and-constructive`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Game](games-and-constructive/game/main.tz) | [513/A](https://codeforces.com/problemset/problem/513/A) | 800 | constructive algorithms, math | 20 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Nicholas and Permutation](games-and-constructive/nicholas-and-permutation/main.tz) | [676/A](https://codeforces.com/problemset/problem/676/A) | 800 | constructive algorithms, implementation | 159 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sasha and Sticks](games-and-constructive/sasha-and-sticks/main.tz) | [832/A](https://codeforces.com/problemset/problem/832/A) | 800 | games, math | 62 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Mahmoud and Ehab and the even-odd game](games-and-constructive/mahmoud-and-ehab-and-the-even-odd-game/main.tz) | [959/A](https://codeforces.com/problemset/problem/959/A) | 800 | games, math | 20 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Definite Game](games-and-constructive/definite-game/main.tz) | [1081/A](https://codeforces.com/problemset/problem/1081/A) | 800 | constructive algorithms, math | 54 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Dasha and Stairs](games-and-constructive/dasha-and-stairs/main.tz) | [761/A](https://codeforces.com/problemset/problem/761/A) | 1000 | brute force, constructive algorithms, implementation, math | 21 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Nastya Is Playing Computer Games](games-and-constructive/nastya-is-playing-computer-games/main.tz) | [1136/B](https://codeforces.com/problemset/problem/1136/B) | 1000 | constructive algorithms, math | 79 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Collective Mindsets (easy)](games-and-constructive/collective-mindsets-easy/main.tz) | [690/A1](https://codeforces.com/problemset/problem/690/A1) | 1100 | - | 30 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Little Frog](games-and-constructive/little-frog/main.tz) | [53/C](https://codeforces.com/problemset/problem/53/C) | 1200 | constructive algorithms | 10 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Gerald is into Art](games-and-constructive/gerald-is-into-art/main.tz) | [560/B](https://codeforces.com/problemset/problem/560/B) | 1200 | constructive algorithms, implementation | 101 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Amity Assessment](games-and-constructive/amity-assessment/main.tz) | [645/A](https://codeforces.com/problemset/problem/645/A) | 1200 | brute force, constructive algorithms, implementation | 102 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Maxim Buys an Apartment](games-and-constructive/maxim-buys-an-apartment/main.tz) | [854/B](https://codeforces.com/problemset/problem/854/B) | 1200 | constructive algorithms, math | 63 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Playing Cubes](games-and-constructive/playing-cubes/main.tz) | [257/B](https://codeforces.com/problemset/problem/257/B) | 1300 | games, greedy, implementation | 40 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Simple Game](games-and-constructive/simple-game/main.tz) | [570/B](https://codeforces.com/problemset/problem/570/B) | 1300 | constructive algorithms, games, greedy, implementation, math | 60 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Cards](games-and-constructive/cards/main.tz) | [626/B](https://codeforces.com/problemset/problem/626/B) | 1300 | constructive algorithms, dp, math | 46 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Segments](games-and-constructive/segments/main.tz) | [909/B](https://codeforces.com/problemset/problem/909/B) | 1300 | constructive algorithms, math | 102 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Permutation](games-and-constructive/lucky-permutation/main.tz) | [286/A](https://codeforces.com/problemset/problem/286/A) | 1400 | constructive algorithms, math | 21 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Restoring Painting](games-and-constructive/restoring-painting/main.tz) | [675/B](https://codeforces.com/problemset/problem/675/B) | 1400 | brute force, constructive algorithms, math | 58 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Mike and Cellphone](games-and-constructive/mike-and-cellphone/main.tz) | [689/A](https://codeforces.com/problemset/problem/689/A) | 1400 | brute force, constructive algorithms, implementation | 94 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Maximal Binary Matrix](games-and-constructive/maximal-binary-matrix/main.tz) | [803/A](https://codeforces.com/problemset/problem/803/A) | 1400 | constructive algorithms | 157 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Three Garlands](games-and-constructive/three-garlands/main.tz) | [911/C](https://codeforces.com/problemset/problem/911/C) | 1400 | brute force, constructive algorithms | 67 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Train](games-and-constructive/train/main.tz) | [74/B](https://codeforces.com/problemset/problem/74/B) | 1500 | dp, games, greedy | 52 | 4 / 4.1 | 4 / 4.2 | 4 / 5.5 | 31 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Pie Rules](games-and-constructive/pie-rules/main.tz) | [859/C](https://codeforces.com/problemset/problem/859/C) | 1500 | dp, games | 70 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Plate Game](games-and-constructive/plate-game/main.tz) | [197/A](https://codeforces.com/problemset/problem/197/A) | 1600 | constructive algorithms, games, math | 95 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Plus and Square Root](games-and-constructive/plus-and-square-root/main.tz) | [715/A](https://codeforces.com/problemset/problem/715/A) | 1600 | constructive algorithms, math | 5 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sequence Transformation](games-and-constructive/sequence-transformation/main.tz) | [1059/C](https://codeforces.com/problemset/problem/1059/C) | 1600 | constructive algorithms, math | 22 | 6 / 11 | 3 / 4.2 | 5 / 5.4 | 34 / 79 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Vasya and Chess](games-and-constructive/vasya-and-chess/main.tz) | [493/D](https://codeforces.com/problemset/problem/493/D) | 1700 | constructive algorithms, games, math | 26 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Board Game](games-and-constructive/board-game/main.tz) | [532/C](https://codeforces.com/problemset/problem/532/C) | 1700 | - | 105 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Polyline](games-and-constructive/polyline/main.tz) | [617/D](https://codeforces.com/problemset/problem/617/D) | 1700 | constructive algorithms, implementation | 54 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Domino (easy version)](games-and-constructive/domino-easy-version/main.tz) | [1551/D1](https://codeforces.com/problemset/problem/1551/D1) | 1700 | constructive algorithms, math | 92 | 4 / 4.1 | 4 / 4.2 | 4 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Tic-tac-toe](games-and-constructive/tic-tac-toe-3-c/main.tz) | [3/C](https://codeforces.com/problemset/problem/3/C) | 1800 | brute force, games, implementation | 175 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.8 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Lucky Number 2](games-and-constructive/lucky-number-2/main.tz) | [145/B](https://codeforces.com/problemset/problem/145/B) | 1800 | constructive algorithms | 73 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Dot](games-and-constructive/dot/main.tz) | [69/D](https://codeforces.com/problemset/problem/69/D) | 1900 | dp, games | 35 | 19 / 8.2 | 18 / 10 | 31 / 12 | 50 / 66 | 55 / 9.4 | 10 / 6.7 | 15 / 6.8 | 6 / 4.1 |
| [What Has Dirichlet Got to Do with That?](games-and-constructive/what-has-dirichlet-got-to-do-with-that/main.tz) | [39/E](https://codeforces.com/problemset/problem/39/E) | 2000 | dp, games | 77 | 9 / 13 | 4 / 4.2 | 17 / 23 | 46 / 58 | 5 / 3.8 | 7 / 10 | 2 / 2.2 | 1 / 0.4 |
| [Sweets Game](games-and-constructive/sweets-game/main.tz) | [63/E](https://codeforces.com/problemset/problem/63/E) | 2000 | bitmasks, dfs and similar, dp, games, implementation | 80 | 27 / 4.9 | 27 / 4.7 | 29 / 6.0 | 73 / 84 | 28 / 3.9 | 28 / 4.7 | 27 / 2.4 | 24 / 1.1 |
| [Beaver Game](games-and-constructive/beaver-game/main.tz) | [78/C](https://codeforces.com/problemset/problem/78/C) | 2000 | dp, games, number theory | 93 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Interesting Game](games-and-constructive/interesting-game/main.tz) | [87/C](https://codeforces.com/problemset/problem/87/C) | 2000 | dp, games, math | 55 | 48 / 5.9 | 51 / 5.6 | 56 / 9.7 | 95 / 68 | 57 / 5.9 | 47 / 5.6 | 46 / 2.9 | 43 / 1.3 |
| [Thanos Nim](games-and-constructive/thanos-nim/main.tz) | [1147/C](https://codeforces.com/problemset/problem/1147/C) | 2000 | games | 70 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Pixels](games-and-constructive/pixels/main.tz) | [209/B](https://codeforces.com/problemset/problem/209/B) | 2100 | constructive algorithms, math | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Yet Another Number Game](games-and-constructive/yet-another-number-game/main.tz) | [282/D](https://codeforces.com/problemset/problem/282/D) | 2100 | dp, games | 117 | 4 / 4.1 | 4 / 4.3 | 5 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Game with Powers](games-and-constructive/game-with-powers/main.tz) | [317/D](https://codeforces.com/problemset/problem/317/D) | 2300 | dp, games | 81 | 4 / 5.9 | 5 / 5.1 | 6 / 7.0 | 31 / 57 | 5 / 5.0 | 4 / 5.4 | 2 / 3.0 | 1 / 1.2 |
| [Collective Mindsets (medium)](games-and-constructive/collective-mindsets-medium/main.tz) | [690/A2](https://codeforces.com/problemset/problem/690/A2) | 2300 | - | 31 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Flatland Fencing](games-and-constructive/flatland-fencing/main.tz) | [154/D](https://codeforces.com/problemset/problem/154/D) | 2400 | games, math | 54 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Game with Strings](games-and-constructive/game-with-strings/main.tz) | [354/B](https://codeforces.com/problemset/problem/354/B) | 2400 | bitmasks, dp, games | 40 | 4 / 4.2 | 4 / 4.4 | 4 / 5.5 | 30 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Dima and Game](games-and-constructive/dima-and-game/main.tz) | [273/E](https://codeforces.com/problemset/problem/273/E) | 2600 | dp, games | 50 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Future Failure](games-and-constructive/future-failure/main.tz) | [838/C](https://codeforces.com/problemset/problem/838/C) | 2800 | dp, games | 21 | 68 / 18 | 81 / 18 | 74 / 38 | 381 / 84 | 81 / 18 | 75 / 25 | 66 / 16 | 62 / 15 |
| [Infinite Game](games-and-constructive/infinite-game/main.tz) | [1784/E](https://codeforces.com/problemset/problem/1784/E) | 3100 | brute force, combinatorics, dp, games, probabilities | 101 | 137 / 4.9 | 128 / 4.7 | 226 / 21 | 2747 / 209 | 293 / 4.2 | 124 / 4.6 | 118 / 2.8 | 114 / 1.1 |

### Searching

Folder `searching`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [New Year and Hurry](searching/new-year-and-hurry/main.tz) | [750/A](https://codeforces.com/problemset/problem/750/A) | 800 | binary search, brute force, implementation, math | 52 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Let's Watch Football](searching/lets-watch-football/main.tz) | [195/A](https://codeforces.com/problemset/problem/195/A) | 1000 | binary search, brute force, math | 49 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Sport Mafia](searching/sport-mafia/main.tz) | [1195/B](https://codeforces.com/problemset/problem/1195/B) | 1000 | binary search, brute force, math | 53 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Rank List](searching/rank-list/main.tz) | [166/A](https://codeforces.com/problemset/problem/166/A) | 1100 | binary search, implementation, sortings | 46 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Benches](searching/benches/main.tz) | [1042/A](https://codeforces.com/problemset/problem/1042/A) | 1100 | binary search, implementation | 65 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Squares and Segments](searching/squares-and-segments/main.tz) | [1099/B](https://codeforces.com/problemset/problem/1099/B) | 1100 | binary search, constructive algorithms, math | 63 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Sanatorium](searching/sanatorium/main.tz) | [732/C](https://codeforces.com/problemset/problem/732/C) | 1200 | binary search, constructive algorithms, greedy, implementation, math | 83 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Chloe and the sequence](searching/chloe-and-the-sequence/main.tz) | [743/B](https://codeforces.com/problemset/problem/743/B) | 1200 | binary search, bitmasks, constructive algorithms, implementation | 39 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Two Cakes](searching/two-cakes/main.tz) | [911/B](https://codeforces.com/problemset/problem/911/B) | 1200 | binary search, brute force, implementation | 135 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Planning The Expedition](searching/planning-the-expedition/main.tz) | [1011/B](https://codeforces.com/problemset/problem/1011/B) | 1200 | binary search, brute force, implementation | 31 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Lucky Numbers (easy)](searching/lucky-numbers-easy/main.tz) | [96/B](https://codeforces.com/problemset/problem/96/B) | 1300 | binary search, bitmasks, brute force | 55 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Funky Numbers](searching/funky-numbers/main.tz) | [192/A](https://codeforces.com/problemset/problem/192/A) | 1300 | binary search, brute force, implementation | 71 | 6 / 6.8 | 5 / 5.1 | 7 / 7.1 | 33 / 58 | 7 / 6.0 | 5 / 5.0 | 2 / 2.9 | 1 / 1.2 |
| [After Training](searching/after-training/main.tz) | [195/B](https://codeforces.com/problemset/problem/195/B) | 1300 | data structures, implementation, math | 29 | 6 / 6.5 | 4 / 5.1 | 7 / 6.2 | 36 / 57 | 5 / 4.6 | 5 / 8.6 | 1 / 3.0 | 1 / 1.4 |
| [Non-square Equation](searching/non-square-equation/main.tz) | [233/B](https://codeforces.com/problemset/problem/233/B) | 1400 | binary search, brute force, math | 48 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Fly, freebies, fly!](searching/fly-freebies-fly/main.tz) | [386/B](https://codeforces.com/problemset/problem/386/B) | 1400 | binary search, brute force, implementation | 30 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Balls Game](searching/balls-game/main.tz) | [430/B](https://codeforces.com/problemset/problem/430/B) | 1400 | brute force, two pointers | 18 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Burning Midnight Oil](searching/burning-midnight-oil/main.tz) | [165/B](https://codeforces.com/problemset/problem/165/B) | 1500 | binary search, implementation | 56 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Frodo and pillows](searching/frodo-and-pillows/main.tz) | [760/B](https://codeforces.com/problemset/problem/760/B) | 1500 | binary search, greedy | 69 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Candies](searching/candies/main.tz) | [991/C](https://codeforces.com/problemset/problem/991/C) | 1500 | binary search, implementation | 69 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Hamburgers](searching/hamburgers/main.tz) | [371/C](https://codeforces.com/problemset/problem/371/C) | 1600 | binary search, brute force | 31 | 4 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Making Sequences is Fun](searching/making-sequences-is-fun/main.tz) | [373/B](https://codeforces.com/problemset/problem/373/B) | 1600 | binary search, implementation, math | 35 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Code For 1](searching/code-for-1/main.tz) | [768/B](https://codeforces.com/problemset/problem/768/B) | 1600 | constructive algorithms, dfs and similar, divide and conquer | 33 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Anton and Fairy Tale](searching/anton-and-fairy-tale/main.tz) | [785/C](https://codeforces.com/problemset/problem/785/C) | 1600 | binary search, math | 223 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Really Big Numbers](searching/really-big-numbers/main.tz) | [817/C](https://codeforces.com/problemset/problem/817/C) | 1600 | binary search, brute force, dp, math | 68 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 27 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Blog Photo](searching/blog-photo/main.tz) | [53/B](https://codeforces.com/problemset/problem/53/B) | 1700 | binary search, implementation | 26 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Ciel and Robot](searching/ciel-and-robot/main.tz) | [321/A](https://codeforces.com/problemset/problem/321/A) | 1700 | binary search, implementation, math | 66 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Color the Fence](searching/color-the-fence/main.tz) | [349/B](https://codeforces.com/problemset/problem/349/B) | 1700 | data structures, dp, greedy, implementation | 30 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [MUH and House of Cards](searching/muh-and-house-of-cards/main.tz) | [471/C](https://codeforces.com/problemset/problem/471/C) | 1700 | binary search, brute force, greedy, math | 28 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 37 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Unfair Poll](searching/unfair-poll/main.tz) | [758/C](https://codeforces.com/problemset/problem/758/C) | 1700 | binary search, constructive algorithms, implementation, math | 111 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Mr. Bender and Square](searching/mr-bender-and-square/main.tz) | [255/D](https://codeforces.com/problemset/problem/255/D) | 1800 | binary search, implementation, math | 60 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Multiplication Table](searching/multiplication-table/main.tz) | [448/D](https://codeforces.com/problemset/problem/448/D) | 1800 | binary search, brute force | 127 | 28 / 4.1 | 28 / 4.2 | 30 / 5.4 | 425 / 57 | 28 / 3.9 | 28 / 4.2 | 25 / 2.2 | 26 / 0.3 |
| [Friends and Presents](searching/friends-and-presents/main.tz) | [483/B](https://codeforces.com/problemset/problem/483/B) | 1800 | binary search, math | 50 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Fight the Monster](searching/fight-the-monster/main.tz) | [487/A](https://codeforces.com/problemset/problem/487/A) | 1800 | binary search, brute force, implementation | 46 | 4 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Maximum Subsequence](searching/maximum-subsequence/main.tz) | [888/E](https://codeforces.com/problemset/problem/888/E) | 1800 | bitmasks, divide and conquer, meet-in-the-middle | 37 | 36 / 11 | 11 / 8.7 | 28 / 16 | 89 / 72 | 23 / 9.3 | 18 / 9.7 | 9 / 8.0 | 10 / 5.6 |
| [Digits Sequence (Hard Edition)](searching/digits-sequence-hard-edition/main.tz) | [1177/B](https://codeforces.com/problemset/problem/1177/B) | 1800 | binary search, divide and conquer, implementation | 125 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Count Triangles](searching/count-triangles/main.tz) | [1355/C](https://codeforces.com/problemset/problem/1355/C) | 1800 | binary search, implementation, math, two pointers | 35 | 6 / 12 | 6 / 11 | 7 / 14 | 43 / 66 | 5 / 11 | 5 / 11 | 2 / 2.2 | 2 / 0.3 |
| [Hot Bath](searching/hot-bath/main.tz) | [126/A](https://codeforces.com/problemset/problem/126/A) | 1900 | binary search, brute force, math | 70 | 6 / 4.1 | 5 / 4.2 | 6 / 5.4 | 37 / 57 | 5 / 3.9 | 6 / 4.2 | 2 / 2.2 | 3 / 0.3 |
| [Number Busters](searching/number-busters/main.tz) | [382/B](https://codeforces.com/problemset/problem/382/B) | 2000 | binary search, math | 23 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [PolandBall and Polygon](searching/polandball-and-polygon/program.tz) | [755/D](https://codeforces.com/problemset/problem/755/D) | 2000 | data structures | 14 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 30 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Hexagons](searching/hexagons/main.tz) | [615/E](https://codeforces.com/problemset/problem/615/E) | 2100 | binary search, implementation, math | 135 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vasya's Function](searching/vasyas-function/main.tz) | [837/E](https://codeforces.com/problemset/problem/837/E) | 2100 | binary search, implementation, math | 46 | 5 / 4.1 | 5 / 4.2 | 7 / 5.5 | 36 / 56 | 6 / 3.9 | 5 / 4.2 | 2 / 2.1 | 4 / 0.4 |
| [Sand Fortress](searching/sand-fortress/main.tz) | [985/D](https://codeforces.com/problemset/problem/985/D) | 2100 | binary search, constructive algorithms, math | 26 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 27 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [OpenStreetMap](searching/openstreetmap/main.tz) | [1195/E](https://codeforces.com/problemset/problem/1195/E) | 2100 | data structures, two pointers | 33 | 148 / 72 | 135 / 72 | 143 / 75 | 6722 / 293 | 159 / 72 | 122 / 72 | 151 / 70 | 169 / 69 |
| [Downloading B++](searching/downloading-b/main.tz) | [883/C](https://codeforces.com/problemset/problem/883/C) | 2300 | binary search, implementation | 122 | 55 / 4.1 | 55 / 4.2 | 58 / 5.4 | 157 / 57 | 54 / 3.9 | 57 / 4.2 | 54 / 2.1 | 84 / 0.4 |
| [Abracadabra](searching/abracadabra/main.tz) | [161/C](https://codeforces.com/problemset/problem/161/C) | 2400 | divide and conquer | 62 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Anniversary](searching/anniversary/main.tz) | [226/C](https://codeforces.com/problemset/problem/226/C) | 2400 | data structures, implementation, math, matrices, number theory | 150 | 10 / 4.1 | 9 / 4.2 | 11 / 5.4 | 36 / 57 | 9 / 3.9 | 9 / 4.2 | 6 / 2.1 | 6 / 0.3 |
| [Four Divisors](searching/four-divisors/main.tz) | [665/F](https://codeforces.com/problemset/problem/665/F) | 2400 | data structures, dp, math, number theory, sortings, two pointers | 27 | 102 / 10 | 97 / 9.0 | 186 / 12 | 154 / 81 | 170 / 8.8 | 97 / 11 | 97 / 7.1 | 93 / 5.7 |
| [Cutlet](searching/cutlet/main.tz) | [939/F](https://codeforces.com/problemset/problem/939/F) | 2400 | data structures, dp | 63 | 28 / 6.8 | 14 / 5.2 | 31 / 11 | 763 / 142 | 16 / 4.9 | 12 / 6.0 | 11 / 3.4 | 9 / 1.8 |
| [Lihmuf Balling](searching/lihmuf-balling/main.tz) | [1866/L](https://codeforces.com/problemset/problem/1866/L) | 2400 | binary search, brute force, math | 39 | 9 / 4.1 | 9 / 4.2 | 10 / 5.4 | 37 / 57 | 9 / 3.9 | 9 / 4.2 | 6 / 2.1 | 7 / 0.3 |
| [Painting Numbers](searching/painting-numbers/main.tz) | [1488/G](https://codeforces.com/problemset/problem/1488/G) | 2500 | *special, data structures, greedy, number theory | 10 | 3 / 4.2 | 4 / 4.2 | 4 / 5.5 | 27 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Willem, Chtholly and Seniorious](searching/willem-chtholly-and-seniorious/main.tz) | [896/C](https://codeforces.com/problemset/problem/896/C) | 2600 | data structures, probabilities | 7 | 19 / 8.2 | 15 / 6.0 | 18 / 11 | 94 / 80 | 15 / 6.5 | 19 / 6.2 | 12 / 3.9 | 13 / 2.4 |
| [Paths](searching/paths/main.tz) | [870/F](https://codeforces.com/problemset/problem/870/F) | 2700 | data structures, number theory | 33 | 154 / 324 | 147 / 340 | 138 / 311 | 297 / 525 | 100 / 289 | 122 / 222 | 91 / 254 | 114 / 252 |
| [You Are Given Some Letters...](searching/you-are-given-some-letters/main.tz) | [1202/F](https://codeforces.com/problemset/problem/1202/F) | 2700 | binary search, implementation, math | 54 | 4 / 4.1 | 4 / 4.2 | 5 / 5.5 | 31 / 57 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Karen and Neighborhood](searching/karen-and-neighborhood/main.tz) | [815/E](https://codeforces.com/problemset/problem/815/E) | 2900 | binary search, constructive algorithms, implementation | 398 | 4 / 4.1 | 4 / 4.3 | 5 / 6.2 | 31 / 57 | 4 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |

### Geometry

Folder `geometry`.

| Problem | Codeforces | Rating | Tags | Tests | tz | Rust | Go | Node | C++ | Blood | Rust, Linux | Rattle, Linux |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Make a triangle!](geometry/make-a-triangle/main.tz) | [1064/A](https://codeforces.com/problemset/problem/1064/A) | 800 | brute force, geometry, math | 28 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Triangle](geometry/triangle-6-a/main.tz) | [6/A](https://codeforces.com/problemset/problem/6/A) | 900 | brute force, geometry | 83 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vasily the Bear and Triangle](geometry/vasily-the-bear-and-triangle/main.tz) | [336/A](https://codeforces.com/problemset/problem/336/A) | 1000 | implementation, math | 30 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Lazy Security Guard](geometry/lazy-security-guard/main.tz) | [859/B](https://codeforces.com/problemset/problem/859/B) | 1000 | brute force, geometry, math | 35 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Cubical Planet](geometry/cubical-planet/main.tz) | [39/D](https://codeforces.com/problemset/problem/39/D) | 1100 | math | 59 | 3 / 4.1 | 3 / 4.2 | 5 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Parallelepiped](geometry/parallelepiped/main.tz) | [224/A](https://codeforces.com/problemset/problem/224/A) | 1100 | brute force, geometry, math | 27 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Wilbur and Swimming Pool](geometry/wilbur-and-swimming-pool/main.tz) | [596/A](https://codeforces.com/problemset/problem/596/A) | 1100 | geometry, implementation | 121 | 3 / 4.1 | 4 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [The Check of the Point](geometry/the-check-of-the-point/main.tz) | [683/A](https://codeforces.com/problemset/problem/683/A) | 1200 | *special, geometry | 70 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Find Color](geometry/find-color/main.tz) | [40/A](https://codeforces.com/problemset/problem/40/A) | 1300 | constructive algorithms, geometry, implementation, math | 70 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Where do I Turn?](geometry/where-do-i-turn/main.tz) | [227/A](https://codeforces.com/problemset/problem/227/A) | 1300 | geometry | 48 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Hopscotch](geometry/hopscotch/main.tz) | [141/B](https://codeforces.com/problemset/problem/141/B) | 1400 | geometry, math | 148 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Point on Spiral](geometry/point-on-spiral/main.tz) | [279/A](https://codeforces.com/problemset/problem/279/A) | 1400 | brute force, geometry, implementation | 32 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Amr and Pins](geometry/amr-and-pins/main.tz) | [507/B](https://codeforces.com/problemset/problem/507/B) | 1400 | geometry, math | 37 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [Arpa and an exam about geometry](geometry/arpa-and-an-exam-about-geometry/main.tz) | [851/B](https://codeforces.com/problemset/problem/851/B) | 1400 | geometry, math | 46 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Inscribed Figures](geometry/inscribed-figures/main.tz) | [1156/A](https://codeforces.com/problemset/problem/1156/A) | 1400 | geometry | 30 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.3 |
| [Triangle](geometry/triangle/main.tz) | [18/A](https://codeforces.com/problemset/problem/18/A) | 1500 | brute force, geometry | 63 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Garage](geometry/garage/main.tz) | [1725/G](https://codeforces.com/problemset/problem/1725/G) | 1500 | binary search, geometry, math | 22 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Magic Box](geometry/magic-box/main.tz) | [231/D](https://codeforces.com/problemset/problem/231/D) | 1600 | brute force, geometry | 35 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Gerald's Hexagon](geometry/geralds-hexagon/main.tz) | [559/A](https://codeforces.com/problemset/problem/559/A) | 1600 | brute force, geometry, math | 26 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Guard Duty (easy)](geometry/guard-duty-easy/main.tz) | [958/E1](https://codeforces.com/problemset/problem/958/E1) | 1600 | brute force, geometry, greedy, math | 51 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Two Squares](geometry/two-squares/main.tz) | [993/A](https://codeforces.com/problemset/problem/993/A) | 1600 | geometry, implementation | 124 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 30 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Four Segments](geometry/four-segments/main.tz) | [14/C](https://codeforces.com/problemset/problem/14/C) | 1700 | brute force, constructive algorithms, geometry, implementation, math | 110 | 3 / 4.1 | 4 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.2 | 1 / 0.4 |
| [New Year Table](geometry/new-year-table/main.tz) | [140/A](https://codeforces.com/problemset/problem/140/A) | 1700 | geometry, math | 46 | 4 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.7 | 1 / 0.3 |
| [White Sheet](geometry/white-sheet/main.tz) | [1216/C](https://codeforces.com/problemset/problem/1216/C) | 1700 | geometry, math | 134 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 28 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Aroma's Search](geometry/aromas-search/main.tz) | [1292/B](https://codeforces.com/problemset/problem/1292/B) | 1700 | brute force, constructive algorithms, geometry, greedy, implementation | 134 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 30 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Turn](geometry/turn/main.tz) | [630/M](https://codeforces.com/problemset/problem/630/M) | 1800 | geometry, math | 79 | 4 / 4.1 | 4 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Special Olympics](geometry/special-olympics/main.tz) | [199/B](https://codeforces.com/problemset/problem/199/B) | 1900 | geometry | 140 | 3 / 4.1 | 4 / 4.2 | 5 / 5.4 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Cupboard and Balloons](geometry/cupboard-and-balloons/main.tz) | [342/C](https://codeforces.com/problemset/problem/342/C) | 1900 | geometry | 48 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 28 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Intersection](geometry/intersection/main.tz) | [21/B](https://codeforces.com/problemset/problem/21/B) | 2000 | implementation, math | 140 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.1 | 1 / 0.3 |
| [Vectors](geometry/vectors/main.tz) | [101/C](https://codeforces.com/problemset/problem/101/C) | 2000 | implementation, math | 226 | 3 / 4.1 | 4 / 4.2 | 5 / 5.5 | 29 / 55 | 3 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Berland Square](geometry/berland-square/main.tz) | [40/C](https://codeforces.com/problemset/problem/40/C) | 2300 | implementation, math | 73 | 4 / 4.1 | 6 / 4.2 | 5 / 5.4 | 33 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.2 | 1 / 0.4 |
| [Hide-and-Seek](geometry/hide-and-seek/main.tz) | [32/E](https://codeforces.com/problemset/problem/32/E) | 2400 | geometry, implementation | 80 | 3 / 4.1 | 3 / 4.2 | 4 / 5.5 | 29 / 55 | 3 / 3.9 | 3 / 4.2 | 1 / 2.2 | 1 / 0.3 |
| [Little Elephant and Triangle](geometry/little-elephant-and-triangle/main.tz) | [220/D](https://codeforces.com/problemset/problem/220/D) | 2500 | geometry, math | 61 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.2 | 1 / 2.1 | 1 / 0.4 |
| [Billiard](geometry/billiard/main.tz) | [982/E](https://codeforces.com/problemset/problem/982/E) | 2600 | geometry, number theory | 101 | 3 / 4.1 | 3 / 4.2 | 5 / 5.4 | 29 / 55 | 4 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.4 |
| [Tennis Rackets](geometry/tennis-rackets/main.tz) | [308/D](https://codeforces.com/problemset/problem/308/D) | 2700 | - | 26 | 228 / 4.1 | 228 / 4.2 | 269 / 5.5 | 234 / 57 | 228 / 3.9 | 231 / 4.2 | 234 / 2.2 | 298 / 0.3 |
| [A Colourful Prospect](geometry/a-colourful-prospect/main.tz) | [933/C](https://codeforces.com/problemset/problem/933/C) | 2700 | geometry, graphs | 130 | 3 / 4.1 | 3 / 4.2 | 4 / 5.4 | 29 / 55 | 3 / 3.9 | 4 / 4.3 | 1 / 2.1 | 1 / 0.3 |
| [Contact](geometry/contact/main.tz) | [68/E](https://codeforces.com/problemset/problem/68/E) | 2900 | geometry | 184 | 113 / 4.1 | 76 / 4.3 | 97 / 12 | 226 / 78 | 127 / 4.0 | 32 / 4.3 | 50 / 2.3 | 23 / 0.4 |
