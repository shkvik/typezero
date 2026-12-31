# Algorithms

1136 Codeforces problems solved in tz, each checked on the official tests. Ten of them are also solved in
Rust, Go, Node, C++, Blood and Rattle, and their time is compared.

- [Ten problems in several languages](#ten-problems-in-several-languages): tz, Rust, Go, Node, C++, Blood,
  Rattle.
- [All problems](#all-problems): the list by topic and how to check it.

## Ten problems in several languages

Each of the ten folders has `main.tz`, `main.rs`, `main.go`, `main.js`, `main.cpp`, `main.blood`, `main.rt`
and a `README.md` with the problem, the solution and the time. A file holds only the solution itself, as on
LeetCode: no `main` and no reading of input. Two of the languages are new and still early previews:

- [Blood](https://github.com/anomalyco/blood) 0.0.28, a systems language.
- [Rattle](https://github.com/anthropics/rattle), a language close to Rust that can also prove a program
  correct. The solutions use its Rust dialect, so `main.rt` is `main.rs` with one more line, and they were
  built without proofs.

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

The folder of a problem holds the solution, `main.tz`, and the tests, `cases.json`. In the ten folders
above `main.tz` is only a function, so the complete program is `program.tz`. Shared helpers are in
`input.tz` (reading the input), `lists.tz` (lists with checked indexes, tables, powers modulo a number)
and `series.tz` (power series over the number theoretic transform).

```
python bench/algorithms/run.py [--debug] [topic or problem ...]
```

It builds every program and runs it on its tests. `run.py graphs` checks one topic, `run.py taxes` one
problem. `--debug` builds without `-O` and checks the owners of every value while the program runs. The
compiler is `build/bin/tz.exe`, or the one in the variable `TZ_EXE`.

The tests come from the dataset [open-r1/codeforces](https://huggingface.co/datasets/open-r1/codeforces),
license CC BY 4.0. Very large tests are left out.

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

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Watermelon](math/formulas/watermelon/main.tz) | [4/A](https://codeforces.com/problemset/problem/4/A) | 800 | brute force, math | 20 |
| [Triangular numbers](math/formulas/triangular-numbers/main.tz) | [47/A](https://codeforces.com/problemset/problem/47/A) | 800 | brute force, math | 71 |
| [Domino piling](math/formulas/domino-piling/main.tz) | [50/A](https://codeforces.com/problemset/problem/50/A) | 800 | greedy, math | 35 |
| [Elephant](math/formulas/elephant/main.tz) | [617/A](https://codeforces.com/problemset/problem/617/A) | 800 | math | 34 |
| [Little Artem and Presents](math/formulas/little-artem-and-presents/main.tz) | [669/A](https://codeforces.com/problemset/problem/669/A) | 800 | math | 26 |
| [Display Size](math/formulas/display-size/main.tz) | [747/A](https://codeforces.com/problemset/problem/747/A) | 800 | brute force, math | 43 |
| [Key races](math/formulas/key-races/main.tz) | [835/A](https://codeforces.com/problemset/problem/835/A) | 800 | math | 32 |
| [Quirky Quantifiers](math/formulas/quirky-quantifiers/main.tz) | [952/A](https://codeforces.com/problemset/problem/952/A) | 800 | math | 30 |
| [Splits](math/formulas/splits/main.tz) | [964/A](https://codeforces.com/problemset/problem/964/A) | 800 | math | 63 |
| [Paper Airplanes](math/formulas/paper-airplanes/main.tz) | [965/A](https://codeforces.com/problemset/problem/965/A) | 800 | math | 18 |
| [Piles With Stones](math/formulas/piles-with-stones/main.tz) | [1013/A](https://codeforces.com/problemset/problem/1013/A) | 800 | math | 91 |
| [Petya and Origami](math/formulas/petya-and-origami/main.tz) | [1080/A](https://codeforces.com/problemset/problem/1080/A) | 800 | math | 34 |
| [Integer Sequence Dividing](math/formulas/integer-sequence-dividing/main.tz) | [1102/A](https://codeforces.com/problemset/problem/1102/A) | 800 | math | 54 |
| [Sea Battle](math/formulas/sea-battle/main.tz) | [1131/A](https://codeforces.com/problemset/problem/1131/A) | 800 | math | 22 |
| [Alex and a Rhombus](math/formulas/alex-and-a-rhombus/main.tz) | [1180/A](https://codeforces.com/problemset/problem/1180/A) | 800 | dp, implementation, math | 60 |
| [Ropewalkers](math/formulas/ropewalkers/main.tz) | [1185/A](https://codeforces.com/problemset/problem/1185/A) | 800 | math | 49 |
| [Accumulation of Dominoes](math/formulas/accumulation-of-dominoes/main.tz) | [1725/A](https://codeforces.com/problemset/problem/1725/A) | 800 | math | 18 |
| [Узкая дорога](math/formulas/1769-a/main.tz) | [1769/A](https://codeforces.com/problemset/problem/1769/A) | 800 | *special, math | 26 |
| [Toy Army](math/formulas/toy-army/main.tz) | [84/A](https://codeforces.com/problemset/problem/84/A) | 900 | math, number theory | 23 |
| [Even Odds](math/formulas/even-odds/main.tz) | [318/A](https://codeforces.com/problemset/problem/318/A) | 900 | math | 25 |
| [Trip For Meal](math/formulas/trip-for-meal/main.tz) | [876/A](https://codeforces.com/problemset/problem/876/A) | 900 | math | 48 |
| [Kitchen Utensils](math/formulas/kitchen-utensils/main.tz) | [1032/A](https://codeforces.com/problemset/problem/1032/A) | 900 | - | 23 |
| [Theatre Square](math/formulas/theatre-square/main.tz) | [1/A](https://codeforces.com/problemset/problem/1/A) | 1000 | math | 20 |
| [Cifera](math/formulas/cifera/main.tz) | [114/A](https://codeforces.com/problemset/problem/114/A) | 1000 | math | 64 |
| [The number of positions](math/formulas/the-number-of-positions/main.tz) | [124/A](https://codeforces.com/problemset/problem/124/A) | 1000 | math | 50 |
| [Help Vasilisa the Wise 2](math/formulas/help-vasilisa-the-wise-2/main.tz) | [143/A](https://codeforces.com/problemset/problem/143/A) | 1000 | brute force, math | 52 |
| [Expression](math/formulas/expression/main.tz) | [479/A](https://codeforces.com/problemset/problem/479/A) | 1000 | brute force, math | 29 |
| [Drazil and Date](math/formulas/drazil-and-date/main.tz) | [515/A](https://codeforces.com/problemset/problem/515/A) | 1000 | math | 40 |
| [Pizza, Pizza, Pizza!!!](math/formulas/pizza-pizza-pizza/main.tz) | [979/A](https://codeforces.com/problemset/problem/979/A) | 1000 | math | 47 |
| [Pair of Toys](math/formulas/pair-of-toys/main.tz) | [1023/B](https://codeforces.com/problemset/problem/1023/B) | 1000 | math | 106 |
| [Function Height](math/formulas/function-height/main.tz) | [1036/A](https://codeforces.com/problemset/problem/1036/A) | 1000 | math | 60 |
| [Buying a TV Set](math/formulas/buying-a-tv-set/main.tz) | [1041/B](https://codeforces.com/problemset/problem/1041/B) | 1000 | math | 75 |
| [Filling Shapes](math/formulas/filling-shapes/main.tz) | [1182/A](https://codeforces.com/problemset/problem/1182/A) | 1000 | dp, math | 22 |
| [BowWow and the Timetable](math/formulas/bowwow-and-the-timetable/main.tz) | [1204/A](https://codeforces.com/problemset/problem/1204/A) | 1000 | math | 50 |
| [Rook, Bishop and King](math/formulas/rook-bishop-and-king/main.tz) | [370/A](https://codeforces.com/problemset/problem/370/A) | 1100 | graphs, math, shortest paths | 42 |
| [The Monster and the Squirrel](math/formulas/the-monster-and-the-squirrel/main.tz) | [592/B](https://codeforces.com/problemset/problem/592/B) | 1100 | math | 24 |
| [Home Numbers](math/formulas/home-numbers/main.tz) | [638/A](https://codeforces.com/problemset/problem/638/A) | 1100 | *special, constructive algorithms, math | 69 |
| [Infinite Sequence](math/formulas/infinite-sequence/main.tz) | [675/A](https://codeforces.com/problemset/problem/675/A) | 1100 | math | 178 |
| [The Eternal Immortality](math/formulas/the-eternal-immortality/main.tz) | [869/B](https://codeforces.com/problemset/problem/869/B) | 1100 | math | 63 |
| [High School: Become Human](math/formulas/high-school-become-human/main.tz) | [987/B](https://codeforces.com/problemset/problem/987/B) | 1100 | math | 48 |
| [Div Times Mod](math/formulas/div-times-mod/main.tz) | [1085/B](https://codeforces.com/problemset/problem/1085/B) | 1100 | math | 28 |
| [Badges](math/formulas/badges/main.tz) | [1214/B](https://codeforces.com/problemset/problem/1214/B) | 1100 | brute force, math | 35 |
| [Pythagorean Theorem II](math/formulas/pythagorean-theorem-ii/main.tz) | [304/A](https://codeforces.com/problemset/problem/304/A) | 1200 | brute force, math | 32 |
| [Simple Molecules](math/formulas/simple-molecules/main.tz) | [344/B](https://codeforces.com/problemset/problem/344/B) | 1200 | brute force, graphs, math | 32 |
| [Table Tennis Game 2](math/formulas/table-tennis-game-2/main.tz) | [765/C](https://codeforces.com/problemset/problem/765/C) | 1200 | math | 279 |
| [Classroom Watch](math/formulas/classroom-watch/main.tz) | [875/A](https://codeforces.com/problemset/problem/875/A) | 1200 | brute force, math | 18 |
| [Minimum Triangulation](math/formulas/minimum-triangulation/main.tz) | [1140/D](https://codeforces.com/problemset/problem/1140/D) | 1200 | dp, greedy, math | 55 |
| [Make Them Equal](math/formulas/make-them-equal/main.tz) | [1154/B](https://codeforces.com/problemset/problem/1154/B) | 1200 | math | 155 |
| [Cookies](math/formulas/cookies/main.tz) | [70/A](https://codeforces.com/problemset/problem/70/A) | 1300 | math | 25 |
| [Plant](math/formulas/plant/main.tz) | [185/A](https://codeforces.com/problemset/problem/185/A) | 1300 | math | 49 |
| [Counting Rhombi](math/formulas/counting-rhombi/main.tz) | [189/B](https://codeforces.com/problemset/problem/189/B) | 1300 | brute force, math | 26 |
| [Okabe and Banana Trees](math/formulas/okabe-and-banana-trees/main.tz) | [821/B](https://codeforces.com/problemset/problem/821/B) | 1300 | brute force, math | 38 |
| [Move and Turn](math/formulas/move-and-turn/main.tz) | [1459/B](https://codeforces.com/problemset/problem/1459/B) | 1300 | dp, math | 18 |
| [Measuring Lengths in Baden](math/formulas/measuring-lengths-in-baden/main.tz) | [125/A](https://codeforces.com/problemset/problem/125/A) | 1400 | math | 22 |
| [Flying Saucer Segments](math/formulas/flying-saucer-segments/main.tz) | [226/A](https://codeforces.com/problemset/problem/226/A) | 1400 | math | 78 |
| [Birthday](math/formulas/birthday/main.tz) | [1068/A](https://codeforces.com/problemset/problem/1068/A) | 1400 | math | 91 |
| [Optimal Currency Exchange](math/formulas/optimal-currency-exchange/main.tz) | [1214/A](https://codeforces.com/problemset/problem/1214/A) | 1400 | brute force, math | 47 |
| [Sum](math/formulas/sum/main.tz) | [49/B](https://codeforces.com/problemset/problem/49/B) | 1500 | math | 67 |
| [Jumping Jack](math/formulas/jumping-jack/main.tz) | [11/B](https://codeforces.com/problemset/problem/11/B) | 1600 | math | 30 |
| [Repaintings](math/formulas/repaintings/main.tz) | [40/B](https://codeforces.com/problemset/problem/40/B) | 1600 | math | 70 |
| [Reflection](math/formulas/reflection/main.tz) | [86/A](https://codeforces.com/problemset/problem/86/A) | 1600 | math | 84 |
| [Help Farmer](math/formulas/help-farmer/main.tz) | [142/A](https://codeforces.com/problemset/problem/142/A) | 1600 | brute force, math | 100 |
| [Dreamoon and Sums](math/formulas/dreamoon-and-sums/main.tz) | [476/C](https://codeforces.com/problemset/problem/476/C) | 1600 | math | 59 |
| [Nastya and a Wardrobe](math/formulas/nastya-and-a-wardrobe/main.tz) | [992/C](https://codeforces.com/problemset/problem/992/C) | 1600 | math | 76 |
| [p-binary](math/formulas/p-binary/main.tz) | [1225/C](https://codeforces.com/problemset/problem/1225/C) | 1600 | bitmasks, brute force, math | 50 |
| [Platforms](math/formulas/platforms/main.tz) | [18/B](https://codeforces.com/problemset/problem/18/B) | 1700 | brute force, math | 35 |
| [Flea](math/formulas/flea/main.tz) | [32/C](https://codeforces.com/problemset/problem/32/C) | 1700 | math | 34 |
| [The Beatles](math/formulas/the-beatles/main.tz) | [1142/A](https://codeforces.com/problemset/problem/1142/A) | 1700 | brute force, math | 37 |
| [Squares](math/formulas/squares/main.tz) | [123/B](https://codeforces.com/problemset/problem/123/B) | 1800 | math | 130 |
| [The Big Race](math/formulas/the-big-race/main.tz) | [592/C](https://codeforces.com/problemset/problem/592/C) | 1800 | math | 114 |
| [The Golden Age](math/formulas/the-golden-age/main.tz) | [813/B](https://codeforces.com/problemset/problem/813/B) | 1800 | brute force, math | 85 |
| [Shovel Sale](math/formulas/shovel-sale/main.tz) | [899/D](https://codeforces.com/problemset/problem/899/D) | 1800 | constructive algorithms, math | 106 |
| [Spongebob and Squares](math/formulas/spongebob-and-squares/main.tz) | [599/D](https://codeforces.com/problemset/problem/599/D) | 1900 | brute force, math | 80 |
| [A rectangle](math/formulas/a-rectangle/main.tz) | [630/E](https://codeforces.com/problemset/problem/630/E) | 1900 | math | 42 |
| [Road to Post Office](math/formulas/road-to-post-office/main.tz) | [702/D](https://codeforces.com/problemset/problem/702/D) | 1900 | math | 129 |
| [Wonder Room](math/formulas/wonder-room/main.tz) | [466/B](https://codeforces.com/problemset/problem/466/B) | 2000 | brute force, math | 33 |
| [A Determined Cleanup](math/formulas/a-determined-cleanup/main.tz) | [933/B](https://codeforces.com/problemset/problem/933/B) | 2000 | math | 40 |
| [Greedy Arkady](math/formulas/greedy-arkady/main.tz) | [965/C](https://codeforces.com/problemset/problem/965/C) | 2000 | math | 25 |
| [Little C Loves 3 II](math/formulas/little-c-loves-3-ii/main.tz) | [1034/B](https://codeforces.com/problemset/problem/1034/B) | 2200 | brute force, constructive algorithms, flows, graph matchings | 52 |
| [Square Equation Roots](math/formulas/square-equation-roots/main.tz) | [50/E](https://codeforces.com/problemset/problem/50/E) | 2300 | math | 50 |
| [Rat Kwesh and Cheese](math/formulas/rat-kwesh-and-cheese/main.tz) | [621/D](https://codeforces.com/problemset/problem/621/D) | 2400 | brute force, constructive algorithms, math | 152 |
| [Olympic Games](math/formulas/olympic-games/main.tz) | [401/E](https://codeforces.com/problemset/problem/401/E) | 2500 | math | 60 |
| [The Sum of the k-th Powers](math/formulas/the-sum-of-the-k-th-powers/main.tz) | [622/F](https://codeforces.com/problemset/problem/622/F) | 2600 | math | 21 |
| [Candies for Children](math/formulas/candies-for-children/main.tz) | [1063/D](https://codeforces.com/problemset/problem/1063/D) | 2600 | brute force, math | 54 |
| [Lucky Interval](math/formulas/lucky-interval/main.tz) | [109/E](https://codeforces.com/problemset/problem/109/E) | 2700 | brute force, math | 166 |
| [Vasya and Polynomial](math/formulas/vasya-and-polynomial/main.tz) | [493/E](https://codeforces.com/problemset/problem/493/E) | 2800 | math | 40 |
| [Security System](math/formulas/security-system/main.tz) | [79/E](https://codeforces.com/problemset/problem/79/E) | 2900 | math | 39 |
| [Circles of Waiting](math/formulas/circles-of-waiting/main.tz) | [963/E](https://codeforces.com/problemset/problem/963/E) | 3100 | math | 123 |

### Math: calculation

Folder `math/calculation`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Chips](math/calculation/chips/main.tz) | [92/A](https://codeforces.com/problemset/problem/92/A) | 800 | implementation, math | 25 |
| [Soft Drinking](math/calculation/soft-drinking/main.tz) | [151/A](https://codeforces.com/problemset/problem/151/A) | 800 | implementation, math | 27 |
| [Perfect Permutation](math/calculation/perfect-permutation/main.tz) | [233/A](https://codeforces.com/problemset/problem/233/A) | 800 | implementation, math | 30 |
| [Calculating Function](math/calculation/calculating-function/main.tz) | [486/A](https://codeforces.com/problemset/problem/486/A) | 800 | implementation, math | 39 |
| [Soldier and Bananas](math/calculation/soldier-and-bananas/main.tz) | [546/A](https://codeforces.com/problemset/problem/546/A) | 800 | brute force, implementation, math | 15 |
| [Vasya the Hipster](math/calculation/vasya-the-hipster/main.tz) | [581/A](https://codeforces.com/problemset/problem/581/A) | 800 | implementation, math | 30 |
| [Professor GukiZ's Robot](math/calculation/professor-gukizs-robot/main.tz) | [620/A](https://codeforces.com/problemset/problem/620/A) | 800 | implementation, math | 75 |
| [Johny Likes Numbers](math/calculation/johny-likes-numbers/main.tz) | [678/A](https://codeforces.com/problemset/problem/678/A) | 800 | implementation, math | 37 |
| [Compote](math/calculation/compote/main.tz) | [746/A](https://codeforces.com/problemset/problem/746/A) | 800 | implementation, math | 84 |
| [Santa Claus and a Place in a Class](math/calculation/santa-claus-and-a-place-in-a-class/main.tz) | [748/A](https://codeforces.com/problemset/problem/748/A) | 800 | implementation, math | 46 |
| [Petr and a calendar](math/calculation/petr-and-a-calendar/main.tz) | [760/A](https://codeforces.com/problemset/problem/760/A) | 800 | implementation, math | 104 |
| [Diplomas and Certificates](math/calculation/diplomas-and-certificates/main.tz) | [818/A](https://codeforces.com/problemset/problem/818/A) | 800 | implementation, math | 44 |
| [Arpa and a research in Mexican wave](math/calculation/arpa-and-a-research-in-mexican-wave/main.tz) | [851/A](https://codeforces.com/problemset/problem/851/A) | 800 | implementation, math | 166 |
| [Left-handers, Right-handers and Ambidexters](math/calculation/left-handers-right-handers-and-ambidexters/main.tz) | [950/A](https://codeforces.com/problemset/problem/950/A) | 800 | implementation, math | 79 |
| [Golden Plate](math/calculation/golden-plate/main.tz) | [1031/A](https://codeforces.com/problemset/problem/1031/A) | 800 | implementation, math | 26 |
| [Elections](math/calculation/elections/main.tz) | [1043/A](https://codeforces.com/problemset/problem/1043/A) | 800 | implementation, math | 47 |
| [The King's Race](math/calculation/the-kings-race/main.tz) | [1075/A](https://codeforces.com/problemset/problem/1075/A) | 800 | implementation, math | 38 |
| [New Year and the Christmas Ornament](math/calculation/new-year-and-the-christmas-ornament/main.tz) | [1091/A](https://codeforces.com/problemset/problem/1091/A) | 800 | brute force, implementation, math | 42 |
| [A pile of stones](math/calculation/a-pile-of-stones/main.tz) | [1159/A](https://codeforces.com/problemset/problem/1159/A) | 800 | implementation, math | 82 |
| [Wizards and Demonstration](math/calculation/wizards-and-demonstration/main.tz) | [168/A](https://codeforces.com/problemset/problem/168/A) | 900 | implementation, math | 43 |
| [Exams](math/calculation/exams/main.tz) | [194/A](https://codeforces.com/problemset/problem/194/A) | 900 | implementation, math | 38 |
| [Vasya and Socks](math/calculation/vasya-and-socks/main.tz) | [460/A](https://codeforces.com/problemset/problem/460/A) | 900 | brute force, implementation, math | 26 |
| [Minimum Difficulty](math/calculation/minimum-difficulty/main.tz) | [496/A](https://codeforces.com/problemset/problem/496/A) | 900 | brute force, implementation, math | 19 |
| [Pineapple Incident](math/calculation/pineapple-incident/main.tz) | [697/A](https://codeforces.com/problemset/problem/697/A) | 900 | implementation, math | 95 |
| [Straight «A»](math/calculation/straight-a/main.tz) | [810/A](https://codeforces.com/problemset/problem/810/A) | 900 | implementation, math | 106 |
| [Modular Exponentiation](math/calculation/modular-exponentiation/main.tz) | [913/A](https://codeforces.com/problemset/problem/913/A) | 900 | implementation, math | 49 |
| [Jamie and Alarm Snooze](math/calculation/jamie-and-alarm-snooze/main.tz) | [916/A](https://codeforces.com/problemset/problem/916/A) | 900 | brute force, implementation, math | 254 |
| [Links and Pearls](math/calculation/links-and-pearls/main.tz) | [980/A](https://codeforces.com/problemset/problem/980/A) | 900 | implementation, math | 69 |
| [Circle Metro](math/calculation/circle-metro/main.tz) | [1169/A](https://codeforces.com/problemset/problem/1169/A) | 900 | implementation, math | 85 |
| [Numbers](math/calculation/numbers-13-a/main.tz) | [13/A](https://codeforces.com/problemset/problem/13/A) | 1000 | implementation, math | 99 |
| [Little Elephant and Function](math/calculation/little-elephant-and-function/main.tz) | [221/A](https://codeforces.com/problemset/problem/221/A) | 1000 | implementation, math | 34 |
| [Buttons](math/calculation/buttons/main.tz) | [268/B](https://codeforces.com/problemset/problem/268/B) | 1000 | implementation, math | 24 |
| [Dima and Friends](math/calculation/dima-and-friends/main.tz) | [272/A](https://codeforces.com/problemset/problem/272/A) | 1000 | implementation, math | 30 |
| [Dreamoon and Stairs](math/calculation/dreamoon-and-stairs/main.tz) | [476/A](https://codeforces.com/problemset/problem/476/A) | 1000 | implementation, math | 35 |
| [Infinite Sequence](math/calculation/infinite-sequence-622-a/main.tz) | [622/A](https://codeforces.com/problemset/problem/622/A) | 1000 | implementation, math | 37 |
| [Tennis Tournament](math/calculation/tennis-tournament/main.tz) | [628/A](https://codeforces.com/problemset/problem/628/A) | 1000 | implementation, math | 38 |
| [Round House](math/calculation/round-house/main.tz) | [659/A](https://codeforces.com/problemset/problem/659/A) | 1000 | implementation, math | 50 |
| [Weather Tomorrow](math/calculation/weather-tomorrow/main.tz) | [847/M](https://codeforces.com/problemset/problem/847/M) | 1000 | implementation, math | 26 |
| [Commentary Boxes](math/calculation/commentary-boxes/main.tz) | [990/A](https://codeforces.com/problemset/problem/990/A) | 1000 | implementation, math | 109 |
| [Game 23](math/calculation/game-23/main.tz) | [1141/A](https://codeforces.com/problemset/problem/1141/A) | 1000 | implementation, math | 77 |
| [Копирование файлов I](math/calculation/i-1769-b1/main.tz) | [1769/B1](https://codeforces.com/problemset/problem/1769/B1) | 1000 | *special, brute force, implementation, math | 38 |
| [Double Cola](math/calculation/double-cola/main.tz) | [82/A](https://codeforces.com/problemset/problem/82/A) | 1100 | implementation, math | 41 |
| [Ternary Logic](math/calculation/ternary-logic/main.tz) | [136/B](https://codeforces.com/problemset/problem/136/B) | 1100 | implementation, math | 101 |
| [Playing with Paper](math/calculation/playing-with-paper/main.tz) | [527/A](https://codeforces.com/problemset/problem/527/A) | 1100 | implementation, math | 46 |
| [Meeting of Old Friends](math/calculation/meeting-of-old-friends/main.tz) | [714/A](https://codeforces.com/problemset/problem/714/A) | 1100 | implementation, math | 96 |
| [Hexadecimal's Numbers](math/calculation/hexadecimals-numbers/main.tz) | [9/C](https://codeforces.com/problemset/problem/9/C) | 1200 | brute force, implementation, math | 36 |
| [Chess](math/calculation/chess/main.tz) | [38/B](https://codeforces.com/problemset/problem/38/B) | 1200 | brute force, implementation, math | 40 |
| [Flea travel](math/calculation/flea-travel/main.tz) | [55/A](https://codeforces.com/problemset/problem/55/A) | 1200 | implementation, math | 83 |
| [Petya and Square](math/calculation/petya-and-square/main.tz) | [112/B](https://codeforces.com/problemset/problem/112/B) | 1200 | implementation, math | 33 |
| [Tiling with Hexagons](math/calculation/tiling-with-hexagons/main.tz) | [216/A](https://codeforces.com/problemset/problem/216/A) | 1200 | implementation, math | 40 |
| [Domino](math/calculation/domino/main.tz) | [353/A](https://codeforces.com/problemset/problem/353/A) | 1200 | implementation, math | 59 |
| [Vanya and Books](math/calculation/vanya-and-books/main.tz) | [552/B](https://codeforces.com/problemset/problem/552/B) | 1200 | implementation, math | 55 |
| [Food on the Plane](math/calculation/food-on-the-plane/main.tz) | [725/B](https://codeforces.com/problemset/problem/725/B) | 1200 | implementation, math | 119 |
| [World Cup](math/calculation/world-cup/main.tz) | [931/B](https://codeforces.com/problemset/problem/931/B) | 1200 | constructive algorithms, implementation | 64 |
| [Square Earth?](math/calculation/square-earth/main.tz) | [57/A](https://codeforces.com/problemset/problem/57/A) | 1300 | dfs and similar, greedy, implementation | 55 |
| [Progress Bar](math/calculation/progress-bar/main.tz) | [71/B](https://codeforces.com/problemset/problem/71/B) | 1300 | implementation, math | 50 |
| [Jzzhu and Sequences](math/calculation/jzzhu-and-sequences/main.tz) | [450/B](https://codeforces.com/problemset/problem/450/B) | 1300 | implementation, math | 74 |
| [Dasha and friends](math/calculation/dasha-and-friends/main.tz) | [761/B](https://codeforces.com/problemset/problem/761/B) | 1300 | brute force, implementation, math | 134 |
| [Maximize Sum of Digits](math/calculation/maximize-sum-of-digits/main.tz) | [770/B](https://codeforces.com/problemset/problem/770/B) | 1300 | *special, implementation, math | 278 |
| [2-3-numbers](math/calculation/2-3-numbers/main.tz) | [926/A](https://codeforces.com/problemset/problem/926/A) | 1300 | implementation, math | 53 |
| [Lara Croft and the New Game](math/calculation/lara-croft-and-the-new-game/main.tz) | [976/B](https://codeforces.com/problemset/problem/976/B) | 1300 | implementation, math | 84 |
| [Factory](math/calculation/factory/main.tz) | [485/A](https://codeforces.com/problemset/problem/485/A) | 1400 | implementation, math, matrices | 23 |
| [Этажи](math/calculation/649-b/main.tz) | [649/B](https://codeforces.com/problemset/problem/649/B) | 1400 | constructive algorithms | 98 |
| [Gabriel and Caterpillar](math/calculation/gabriel-and-caterpillar/main.tz) | [652/A](https://codeforces.com/problemset/problem/652/A) | 1400 | implementation, math | 76 |
| [Make a Square](math/calculation/make-a-square/main.tz) | [962/C](https://codeforces.com/problemset/problem/962/C) | 1400 | brute force, implementation, math | 70 |
| [Gourmet Cat](math/calculation/gourmet-cat/main.tz) | [1154/C](https://codeforces.com/problemset/problem/1154/C) | 1400 | implementation, math | 56 |
| [Trains](math/calculation/trains/main.tz) | [87/A](https://codeforces.com/problemset/problem/87/A) | 1500 | implementation, math | 57 |
| [Escape](math/calculation/escape/main.tz) | [148/B](https://codeforces.com/problemset/problem/148/B) | 1500 | implementation, math | 65 |
| [Music](math/calculation/music/main.tz) | [569/A](https://codeforces.com/problemset/problem/569/A) | 1500 | implementation, math | 33 |
| [Pyramid of Glasses](math/calculation/pyramid-of-glasses/main.tz) | [676/B](https://codeforces.com/problemset/problem/676/B) | 1500 | implementation, math, math | 121 |
| [Tram](math/calculation/tram/main.tz) | [746/C](https://codeforces.com/problemset/problem/746/C) | 1600 | constructive algorithms, implementation, math | 47 |
| [About Bacteria](math/calculation/about-bacteria/main.tz) | [198/A](https://codeforces.com/problemset/problem/198/A) | 1700 | implementation, math | 114 |
| [Polo the Penguin and XOR operation](math/calculation/polo-the-penguin-and-xor-operation/main.tz) | [288/C](https://codeforces.com/problemset/problem/288/C) | 1700 | implementation, math | 23 |
| [Rectangle Puzzle II](math/calculation/rectangle-puzzle-ii/main.tz) | [303/B](https://codeforces.com/problemset/problem/303/B) | 1700 | implementation, math | 56 |
| [Continued Fractions](math/calculation/continued-fractions/main.tz) | [305/B](https://codeforces.com/problemset/problem/305/B) | 1700 | brute force, implementation, math | 49 |
| [Guest From the Past](math/calculation/guest-from-the-past/main.tz) | [625/A](https://codeforces.com/problemset/problem/625/A) | 1700 | implementation, math | 83 |
| [Harry Potter and Three Spells](math/calculation/harry-potter-and-three-spells/main.tz) | [65/A](https://codeforces.com/problemset/problem/65/A) | 1800 | implementation, math | 124 |
| [Problem for Nazar](math/calculation/problem-for-nazar/main.tz) | [1151/C](https://codeforces.com/problemset/problem/1151/C) | 1800 | constructive algorithms, math | 46 |
| [Mike and Frog](math/calculation/mike-and-frog/main.tz) | [547/A](https://codeforces.com/problemset/problem/547/A) | 2200 | brute force, greedy, implementation, math | 75 |
| [Knitting Batik](math/calculation/knitting-batik/main.tz) | [1575/K](https://codeforces.com/problemset/problem/1575/K) | 2200 | implementation, math | 30 |

### Implementation: text

Folder `implementation/text`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Super Agent](implementation/text/super-agent/main.tz) | [12/A](https://codeforces.com/problemset/problem/12/A) | 800 | implementation | 40 |
| [Sleuth](implementation/text/sleuth/main.tz) | [49/A](https://codeforces.com/problemset/problem/49/A) | 800 | implementation | 35 |
| [Ultra-Fast Mathematician](implementation/text/ultra-fast-mathematician/main.tz) | [61/A](https://codeforces.com/problemset/problem/61/A) | 800 | implementation | 102 |
| [Nearly Lucky Number](implementation/text/nearly-lucky-number/main.tz) | [110/A](https://codeforces.com/problemset/problem/110/A) | 800 | implementation | 34 |
| [Lucky Ticket](implementation/text/lucky-ticket/main.tz) | [146/A](https://codeforces.com/problemset/problem/146/A) | 800 | implementation | 46 |
| [Colorful Stones (Simplified Edition)](implementation/text/colorful-stones-simplified-edition/main.tz) | [265/A](https://codeforces.com/problemset/problem/265/A) | 800 | implementation | 19 |
| [Stones on the Table](implementation/text/stones-on-the-table/main.tz) | [266/A](https://codeforces.com/problemset/problem/266/A) | 800 | implementation | 34 |
| [Soroban](implementation/text/soroban/main.tz) | [363/A](https://codeforces.com/problemset/problem/363/A) | 800 | implementation | 36 |
| [Password Check](implementation/text/password-check/main.tz) | [411/A](https://codeforces.com/problemset/problem/411/A) | 800 | *special, implementation | 81 |
| [Fox And Snake](implementation/text/fox-and-snake/main.tz) | [510/A](https://codeforces.com/problemset/problem/510/A) | 800 | implementation | 28 |
| [Hulk](implementation/text/hulk/main.tz) | [705/A](https://codeforces.com/problemset/problem/705/A) | 800 | implementation | 21 |
| [King Moves](implementation/text/king-moves/main.tz) | [710/A](https://codeforces.com/problemset/problem/710/A) | 800 | implementation | 24 |
| [One-dimensional Japanese Crossword](implementation/text/one-dimensional-japanese-crossword/main.tz) | [721/A](https://codeforces.com/problemset/problem/721/A) | 800 | implementation | 54 |
| [Text Volume](implementation/text/text-volume/main.tz) | [837/A](https://codeforces.com/problemset/problem/837/A) | 800 | implementation | 29 |
| [Between the Offices](implementation/text/between-the-offices/main.tz) | [867/A](https://codeforces.com/problemset/problem/867/A) | 800 | implementation | 34 |
| [Word Correction](implementation/text/word-correction/main.tz) | [938/A](https://codeforces.com/problemset/problem/938/A) | 800 | implementation | 49 |
| [A+B?](implementation/text/a-b/main.tz) | [1772/A](https://codeforces.com/problemset/problem/1772/A) | 800 | implementation | 29 |
| [Codecraft III](implementation/text/codecraft-iii/main.tz) | [45/A](https://codeforces.com/problemset/problem/45/A) | 900 | implementation | 25 |
| [Rock-paper-scissors](implementation/text/rock-paper-scissors/main.tz) | [48/A](https://codeforces.com/problemset/problem/48/A) | 900 | implementation, schedules | 27 |
| [HQ9+](implementation/text/hq9/main.tz) | [133/A](https://codeforces.com/problemset/problem/133/A) | 900 | implementation | 85 |
| [Collecting Beats is Fun](implementation/text/collecting-beats-is-fun/main.tz) | [373/A](https://codeforces.com/problemset/problem/373/A) | 900 | implementation | 27 |
| [George and Sleep](implementation/text/george-and-sleep/main.tz) | [387/A](https://codeforces.com/problemset/problem/387/A) | 900 | implementation | 47 |
| [Squats](implementation/text/squats/main.tz) | [424/A](https://codeforces.com/problemset/problem/424/A) | 900 | implementation | 32 |
| [inc ARG](implementation/text/inc-arg/main.tz) | [465/A](https://codeforces.com/problemset/problem/465/A) | 900 | implementation | 33 |
| [Keyboard](implementation/text/keyboard/main.tz) | [474/A](https://codeforces.com/problemset/problem/474/A) | 900 | implementation | 31 |
| [A and B and Chess](implementation/text/a-and-b-and-chess/main.tz) | [519/A](https://codeforces.com/problemset/problem/519/A) | 900 | implementation | 65 |
| [New Year and Days](implementation/text/new-year-and-days/main.tz) | [611/A](https://codeforces.com/problemset/problem/611/A) | 900 | implementation | 38 |
| [The Time](implementation/text/the-time/main.tz) | [622/B](https://codeforces.com/problemset/problem/622/B) | 900 | implementation | 59 |
| [The Useless Toy](implementation/text/the-useless-toy/main.tz) | [834/A](https://codeforces.com/problemset/problem/834/A) | 900 | implementation | 47 |
| [Reversing Encryption](implementation/text/reversing-encryption/main.tz) | [999/B](https://codeforces.com/problemset/problem/999/B) | 900 | implementation | 20 |
| [Card Game](implementation/text/card-game/main.tz) | [106/A](https://codeforces.com/problemset/problem/106/A) | 1000 | implementation | 78 |
| [Checking the Calendar](implementation/text/checking-the-calendar/main.tz) | [724/A](https://codeforces.com/problemset/problem/724/A) | 1000 | implementation | 68 |
| [Grasshopper And the String](implementation/text/grasshopper-and-the-string/main.tz) | [733/A](https://codeforces.com/problemset/problem/733/A) | 1000 | implementation | 70 |
| [Div. 64](implementation/text/div-64/main.tz) | [887/A](https://codeforces.com/problemset/problem/887/A) | 1000 | implementation | 98 |
| [Middle of the Contest](implementation/text/middle-of-the-contest/main.tz) | [1133/A](https://codeforces.com/problemset/problem/1133/A) | 1000 | implementation | 66 |
| [Bayan Bus](implementation/text/bayan-bus/main.tz) | [475/A](https://codeforces.com/problemset/problem/475/A) | 1100 | implementation | 35 |
| [Digital Counter](implementation/text/digital-counter/main.tz) | [495/A](https://codeforces.com/problemset/problem/495/A) | 1100 | implementation | 29 |
| [Coins](implementation/text/coins-47-b/main.tz) | [47/B](https://codeforces.com/problemset/problem/47/B) | 1200 | implementation | 50 |
| [Unary](implementation/text/unary/main.tz) | [133/B](https://codeforces.com/problemset/problem/133/B) | 1200 | implementation | 67 |
| [PawnChess](implementation/text/pawnchess/main.tz) | [592/A](https://codeforces.com/problemset/problem/592/A) | 1200 | implementation | 56 |
| [Obtaining the String](implementation/text/obtaining-the-string/main.tz) | [1015/B](https://codeforces.com/problemset/problem/1015/B) | 1200 | implementation | 48 |
| [The Child and Homework](implementation/text/the-child-and-homework/main.tz) | [437/A](https://codeforces.com/problemset/problem/437/A) | 1300 | implementation | 35 |
| [Tritonic Iridescence](implementation/text/tritonic-iridescence/main.tz) | [957/A](https://codeforces.com/problemset/problem/957/A) | 1300 | implementation | 45 |
| [Vasya and Golden Ticket](implementation/text/vasya-and-golden-ticket/main.tz) | [1030/C](https://codeforces.com/problemset/problem/1030/C) | 1300 | implementation | 86 |
| [Orange](implementation/text/orange/main.tz) | [290/D](https://codeforces.com/problemset/problem/290/D) | 1400 | *special, implementation | 44 |
| [Draw Brackets!](implementation/text/draw-brackets/main.tz) | [770/D](https://codeforces.com/problemset/problem/770/D) | 1400 | *special, implementation | 40 |
| [Tic-Tac-Toe](implementation/text/tic-tac-toe/main.tz) | [904/B](https://codeforces.com/problemset/problem/904/B) | 1400 | - | 20 |
| [Death Stars (easy)](implementation/text/death-stars-easy/main.tz) | [958/A1](https://codeforces.com/problemset/problem/958/A1) | 1400 | implementation | 36 |
| [Martian Clock](implementation/text/martian-clock/main.tz) | [149/B](https://codeforces.com/problemset/problem/149/B) | 1600 | implementation | 77 |
| [Buses Between Cities](implementation/text/buses-between-cities/main.tz) | [665/A](https://codeforces.com/problemset/problem/665/A) | 1600 | implementation | 31 |
| [Game of chess unfinished](implementation/text/game-of-chess-unfinished/main.tz) | [42/B](https://codeforces.com/problemset/problem/42/B) | 1700 | implementation | 71 |
| [The Great Game](implementation/text/the-great-game/main.tz) | [409/A](https://codeforces.com/problemset/problem/409/A) | 1700 | *special | 35 |
| [Reformat the String](implementation/text/reformat-the-string/main.tz) | [683/F](https://codeforces.com/problemset/problem/683/F) | 1800 | *special | 30 |
| [Ace It!](implementation/text/ace-it/main.tz) | [656/F](https://codeforces.com/problemset/problem/656/F) | 1900 | *special | 33 |
| [You're a Professional](implementation/text/youre-a-professional/main.tz) | [656/G](https://codeforces.com/problemset/problem/656/G) | 1900 | *special | 33 |
| [The Fraction](implementation/text/the-fraction/main.tz) | [683/G](https://codeforces.com/problemset/problem/683/G) | 1900 | *special | 20 |
| [Touchy-Feely Palindromes](implementation/text/touchy-feely-palindromes/main.tz) | [784/D](https://codeforces.com/problemset/problem/784/D) | 1900 | *special, implementation | 25 |
| [Crossword](implementation/text/crossword/main.tz) | [47/C](https://codeforces.com/problemset/problem/47/C) | 2000 | implementation | 51 |
| [Without Text](implementation/text/without-text/main.tz) | [656/C](https://codeforces.com/problemset/problem/656/C) | 2000 | *special | 39 |
| [Rosetta Problem](implementation/text/rosetta-problem/main.tz) | [656/D](https://codeforces.com/problemset/problem/656/D) | 2100 | *special | 25 |
| [Inverse Function](implementation/text/inverse-function/main.tz) | [39/G](https://codeforces.com/problemset/problem/39/G) | 2400 | implementation | 41 |
| [2 + 2 != 4](implementation/text/2-2-4/main.tz) | [952/F](https://codeforces.com/problemset/problem/952/F) | 2400 | - | 25 |

### Implementation: lists

Folder `implementation/lists`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Presents](implementation/lists/presents/main.tz) | [136/A](https://codeforces.com/problemset/problem/136/A) | 800 | implementation | 101 |
| [Arrival of the General](implementation/lists/arrival-of-the-general/main.tz) | [144/A](https://codeforces.com/problemset/problem/144/A) | 800 | implementation | 39 |
| [Next Round](implementation/lists/next-round/main.tz) | [158/A](https://codeforces.com/problemset/problem/158/A) | 800 | *special, implementation | 50 |
| [Good Matrix Elements](implementation/lists/good-matrix-elements/main.tz) | [177/A1](https://codeforces.com/problemset/problem/177/A1) | 800 | implementation | 17 |
| [Is your horseshoe on the other hoof?](implementation/lists/is-your-horseshoe-on-the-other-hoof/main.tz) | [228/A](https://codeforces.com/problemset/problem/228/A) | 800 | implementation | 34 |
| [Greg's Workout](implementation/lists/gregs-workout/main.tz) | [255/A](https://codeforces.com/problemset/problem/255/A) | 800 | implementation | 61 |
| [Beautiful Matrix](implementation/lists/beautiful-matrix/main.tz) | [263/A](https://codeforces.com/problemset/problem/263/A) | 800 | implementation | 25 |
| [Sereja and Mugs](implementation/lists/sereja-and-mugs/main.tz) | [426/A](https://codeforces.com/problemset/problem/426/A) | 800 | implementation | 42 |
| [Rewards](implementation/lists/rewards/main.tz) | [448/A](https://codeforces.com/problemset/problem/448/A) | 800 | implementation | 25 |
| [Bear and Reverse Radewoosh](implementation/lists/bear-and-reverse-radewoosh/main.tz) | [658/A](https://codeforces.com/problemset/problem/658/A) | 800 | implementation | 29 |
| [Bear and Game](implementation/lists/bear-and-game/main.tz) | [673/A](https://codeforces.com/problemset/problem/673/A) | 800 | implementation | 34 |
| [Bear and Five Cards](implementation/lists/bear-and-five-cards/main.tz) | [680/A](https://codeforces.com/problemset/problem/680/A) | 800 | constructive algorithms, implementation | 48 |
| [Fingerprints](implementation/lists/fingerprints/main.tz) | [994/A](https://codeforces.com/problemset/problem/994/A) | 800 | implementation | 31 |
| [Polycarp's Pockets](implementation/lists/polycarps-pockets/main.tz) | [1003/A](https://codeforces.com/problemset/problem/1003/A) | 800 | implementation | 37 |
| [Lights Out](implementation/lists/lights-out/main.tz) | [275/A](https://codeforces.com/problemset/problem/275/A) | 900 | implementation | 33 |
| [Mashmokh and Lights](implementation/lists/mashmokh-and-lights/main.tz) | [415/A](https://codeforces.com/problemset/problem/415/A) | 900 | implementation | 31 |
| [Contest](implementation/lists/contest/main.tz) | [501/A](https://codeforces.com/problemset/problem/501/A) | 900 | implementation | 40 |
| [Alena's Schedule](implementation/lists/alenas-schedule/main.tz) | [586/A](https://codeforces.com/problemset/problem/586/A) | 900 | implementation | 60 |
| [Arya and Bran](implementation/lists/arya-and-bran/main.tz) | [839/A](https://codeforces.com/problemset/problem/839/A) | 900 | implementation | 60 |
| [Garden](implementation/lists/garden/main.tz) | [915/A](https://codeforces.com/problemset/problem/915/A) | 900 | implementation | 83 |
| [Petr and Book](implementation/lists/petr-and-book/main.tz) | [139/A](https://codeforces.com/problemset/problem/139/A) | 1000 | implementation | 49 |
| [Sereja and Coat Rack](implementation/lists/sereja-and-coat-rack/main.tz) | [368/A](https://codeforces.com/problemset/problem/368/A) | 1000 | implementation | 35 |
| [Queue on Bus Stop](implementation/lists/queue-on-bus-stop/main.tz) | [435/A](https://codeforces.com/problemset/problem/435/A) | 1000 | implementation | 34 |
| [Jzzhu and Children](implementation/lists/jzzhu-and-children/main.tz) | [450/A](https://codeforces.com/problemset/problem/450/A) | 1000 | implementation | 49 |
| [Uncowed Forces](implementation/lists/uncowed-forces/main.tz) | [604/A](https://codeforces.com/problemset/problem/604/A) | 1000 | implementation | 57 |
| [Bear and Finding Criminals](implementation/lists/bear-and-finding-criminals/main.tz) | [680/B](https://codeforces.com/problemset/problem/680/B) | 1000 | constructive algorithms, implementation | 24 |
| [Pupils Redistribution](implementation/lists/pupils-redistribution/main.tz) | [779/A](https://codeforces.com/problemset/problem/779/A) | 1000 | constructive algorithms, math | 81 |
| [Unimodal Array](implementation/lists/unimodal-array/main.tz) | [831/A](https://codeforces.com/problemset/problem/831/A) | 1000 | implementation | 101 |
| [Odds and Ends](implementation/lists/odds-and-ends/main.tz) | [849/A](https://codeforces.com/problemset/problem/849/A) | 1000 | implementation | 74 |
| [If at first you don't succeed...](implementation/lists/if-at-first-you-dont-succeed/main.tz) | [991/A](https://codeforces.com/problemset/problem/991/A) | 1000 | implementation | 76 |
| [Roman and Browser](implementation/lists/roman-and-browser/main.tz) | [1100/A](https://codeforces.com/problemset/problem/1100/A) | 1000 | implementation | 85 |
| [TV Subscriptions (Easy Version)](implementation/lists/tv-subscriptions-easy-version/main.tz) | [1225/B1](https://codeforces.com/problemset/problem/1225/B1) | 1000 | implementation | 26 |
| [MUH and Sticks](implementation/lists/muh-and-sticks/main.tz) | [471/A](https://codeforces.com/problemset/problem/471/A) | 1100 | implementation | 29 |
| [Initial Bet](implementation/lists/initial-bet/main.tz) | [478/A](https://codeforces.com/problemset/problem/478/A) | 1100 | implementation | 19 |
| [Vitya in the Countryside](implementation/lists/vitya-in-the-countryside/main.tz) | [719/A](https://codeforces.com/problemset/problem/719/A) | 1100 | implementation | 56 |
| [Chess Placing](implementation/lists/chess-placing/main.tz) | [985/A](https://codeforces.com/problemset/problem/985/A) | 1100 | implementation | 27 |
| [Data Recovery](implementation/lists/data-recovery/main.tz) | [413/A](https://codeforces.com/problemset/problem/413/A) | 1200 | implementation | 68 |
| [Magic Spheres](implementation/lists/magic-spheres/main.tz) | [606/A](https://codeforces.com/problemset/problem/606/A) | 1200 | implementation | 79 |
| [Sagheer and Crossroads](implementation/lists/sagheer-and-crossroads/main.tz) | [812/A](https://codeforces.com/problemset/problem/812/A) | 1200 | implementation | 93 |
| [Months and Years](implementation/lists/months-and-years/main.tz) | [899/B](https://codeforces.com/problemset/problem/899/B) | 1200 | implementation | 62 |
| [Browser](implementation/lists/browser/main.tz) | [915/B](https://codeforces.com/problemset/problem/915/B) | 1300 | implementation | 229 |
| [Soldier and Cards](implementation/lists/soldier-and-cards/main.tz) | [546/C](https://codeforces.com/problemset/problem/546/C) | 1400 | brute force, dfs and similar, games | 81 |
| [Square and Rectangles](implementation/lists/square-and-rectangles/main.tz) | [325/A](https://codeforces.com/problemset/problem/325/A) | 1500 | implementation | 68 |
| [Lightsabers (easy)](implementation/lists/lightsabers-easy/main.tz) | [958/F1](https://codeforces.com/problemset/problem/958/F1) | 1500 | implementation | 69 |
| [Ravioli Sort](implementation/lists/ravioli-sort/main.tz) | [952/C](https://codeforces.com/problemset/problem/952/C) | 1600 | implementation | 40 |
| [Magnum Opus](implementation/lists/magnum-opus/main.tz) | [409/C](https://codeforces.com/problemset/problem/409/C) | 1700 | *special | 39 |
| [IQ Test](implementation/lists/iq-test-328-a/main.tz) | [328/A](https://codeforces.com/problemset/problem/328/A) | 1800 | implementation | 46 |
| [INTERCALC](implementation/lists/intercalc/main.tz) | [784/C](https://codeforces.com/problemset/problem/784/C) | 1800 | *special, implementation | 30 |
| [Out of Controls](implementation/lists/out-of-controls/main.tz) | [656/E](https://codeforces.com/problemset/problem/656/E) | 2000 | *special | 37 |

### Implementation: numbers

Folder `implementation/numbers`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Blackjack](implementation/numbers/blackjack/main.tz) | [104/A](https://codeforces.com/problemset/problem/104/A) | 800 | implementation | 25 |
| [Epic Game](implementation/numbers/epic-game/main.tz) | [119/A](https://codeforces.com/problemset/problem/119/A) | 800 | implementation | 45 |
| [Coder](implementation/numbers/coder/main.tz) | [384/A](https://codeforces.com/problemset/problem/384/A) | 800 | implementation | 8 |
| [Vanya and Cubes](implementation/numbers/vanya-and-cubes/main.tz) | [492/A](https://codeforces.com/problemset/problem/492/A) | 800 | implementation | 25 |
| [Patrick and Shopping](implementation/numbers/patrick-and-shopping/main.tz) | [599/A](https://codeforces.com/problemset/problem/599/A) | 800 | implementation | 21 |
| [Slime Combining](implementation/numbers/slime-combining/main.tz) | [618/A](https://codeforces.com/problemset/problem/618/A) | 800 | implementation | 27 |
| [Summer Camp](implementation/numbers/summer-camp/main.tz) | [672/A](https://codeforces.com/problemset/problem/672/A) | 800 | implementation | 37 |
| [Mishka and Game](implementation/numbers/mishka-and-game/main.tz) | [703/A](https://codeforces.com/problemset/problem/703/A) | 800 | implementation | 69 |
| [Bear and Big Brother](implementation/numbers/bear-and-big-brother/main.tz) | [791/A](https://codeforces.com/problemset/problem/791/A) | 800 | implementation | 62 |
| [Tricky Alchemy](implementation/numbers/tricky-alchemy/main.tz) | [912/A](https://codeforces.com/problemset/problem/912/A) | 800 | implementation | 38 |
| [Elevator or Stairs?](implementation/numbers/elevator-or-stairs/main.tz) | [1054/A](https://codeforces.com/problemset/problem/1054/A) | 800 | implementation | 61 |
| [Snowball](implementation/numbers/snowball/main.tz) | [1099/A](https://codeforces.com/problemset/problem/1099/A) | 800 | implementation | 58 |
| [Zoning Restrictions Again](implementation/numbers/zoning-restrictions-again/main.tz) | [1162/A](https://codeforces.com/problemset/problem/1162/A) | 800 | implementation | 29 |
| [Nearest Interesting Number](implementation/numbers/nearest-interesting-number/main.tz) | [1183/A](https://codeforces.com/problemset/problem/1183/A) | 800 | implementation | 28 |
| [Vus the Cossack and a Contest](implementation/numbers/vus-the-cossack-and-a-contest/main.tz) | [1186/A](https://codeforces.com/problemset/problem/1186/A) | 800 | implementation | 25 |
| [Dislike of Threes](implementation/numbers/dislike-of-threes/main.tz) | [1560/A](https://codeforces.com/problemset/problem/1560/A) | 800 | implementation | 27 |
| [Ilya and Bank Account](implementation/numbers/ilya-and-bank-account/main.tz) | [313/A](https://codeforces.com/problemset/problem/313/A) | 900 | implementation, number theory | 47 |
| [Game With Sticks](implementation/numbers/game-with-sticks/main.tz) | [451/A](https://codeforces.com/problemset/problem/451/A) | 900 | implementation | 28 |
| [Lucky Year](implementation/numbers/lucky-year/main.tz) | [808/A](https://codeforces.com/problemset/problem/808/A) | 900 | implementation | 271 |
| [Mister B and Book Reading](implementation/numbers/mister-b-and-book-reading/main.tz) | [820/A](https://codeforces.com/problemset/problem/820/A) | 900 | implementation | 110 |
| [Chess For Three](implementation/numbers/chess-for-three/main.tz) | [893/A](https://codeforces.com/problemset/problem/893/A) | 900 | implementation | 37 |
| [Life Without Zeros](implementation/numbers/life-without-zeros/main.tz) | [75/A](https://codeforces.com/problemset/problem/75/A) | 1000 | implementation | 43 |
| [New Year Candles](implementation/numbers/new-year-candles/main.tz) | [379/A](https://codeforces.com/problemset/problem/379/A) | 1000 | implementation | 32 |
| [Seating On Bus](implementation/numbers/seating-on-bus/main.tz) | [660/B](https://codeforces.com/problemset/problem/660/B) | 1000 | implementation | 23 |
| [Shell Game](implementation/numbers/shell-game/main.tz) | [777/A](https://codeforces.com/problemset/problem/777/A) | 1000 | constructive algorithms, implementation, math | 68 |
| [Digits Sequence (Easy Edition)](implementation/numbers/digits-sequence-easy-edition/main.tz) | [1177/A](https://codeforces.com/problemset/problem/1177/A) | 1000 | implementation | 81 |
| [Lucky Sum](implementation/numbers/lucky-sum/main.tz) | [121/A](https://codeforces.com/problemset/problem/121/A) | 1100 | implementation | 42 |
| [Reachable Numbers](implementation/numbers/reachable-numbers/main.tz) | [1157/A](https://codeforces.com/problemset/problem/1157/A) | 1100 | implementation | 130 |
| [Mysterious numbers - 1](implementation/numbers/mysterious-numbers-1/main.tz) | [171/A](https://codeforces.com/problemset/problem/171/A) | 1200 | *special, constructive algorithms | 41 |
| [Cheap Travel](implementation/numbers/cheap-travel/main.tz) | [466/A](https://codeforces.com/problemset/problem/466/A) | 1200 | implementation | 19 |
| [Little Elephant and Numbers](implementation/numbers/little-elephant-and-numbers/main.tz) | [221/B](https://codeforces.com/problemset/problem/221/B) | 1300 | implementation | 39 |
| [Cloning Toys](implementation/numbers/cloning-toys/main.tz) | [922/A](https://codeforces.com/problemset/problem/922/A) | 1300 | implementation | 52 |
| [Special Offer! Super Price 999 Bourles!](implementation/numbers/special-offer-super-price-999-bourles/main.tz) | [219/B](https://codeforces.com/problemset/problem/219/B) | 1400 | implementation | 102 |
| [Mysterious strings](implementation/numbers/mysterious-strings/main.tz) | [290/A](https://codeforces.com/problemset/problem/290/A) | 1400 | *special, implementation | 40 |
| [Race Against Time](implementation/numbers/race-against-time/main.tz) | [868/B](https://codeforces.com/problemset/problem/868/B) | 1400 | implementation | 133 |
| [Cola](implementation/numbers/cola/main.tz) | [44/B](https://codeforces.com/problemset/problem/44/B) | 1500 | implementation | 40 |
| [QR code](implementation/numbers/qr-code/main.tz) | [290/B](https://codeforces.com/problemset/problem/290/B) | 1500 | *special, implementation | 36 |
| [A + B Strikes Back](implementation/numbers/a-b-strikes-back/main.tz) | [409/H](https://codeforces.com/problemset/problem/409/H) | 1500 | *special, brute force, constructive algorithms, dsu, implementation | 20 |
| [Mysterious numbers - 2](implementation/numbers/mysterious-numbers-2/main.tz) | [171/G](https://codeforces.com/problemset/problem/171/G) | 1600 | *special | 15 |
| [The Same Calendar](implementation/numbers/the-same-calendar/main.tz) | [678/B](https://codeforces.com/problemset/problem/678/B) | 1600 | implementation | 40 |
| [Heidi and the Turing Test (Easy)](implementation/numbers/heidi-and-the-turing-test-easy/main.tz) | [1184/C1](https://codeforces.com/problemset/problem/1184/C1) | 1600 | implementation | 47 |
| [Codeforces World Finals](implementation/numbers/codeforces-world-finals/main.tz) | [30/B](https://codeforces.com/problemset/problem/30/B) | 1700 | implementation | 82 |
| [Frames](implementation/numbers/frames/main.tz) | [93/A](https://codeforces.com/problemset/problem/93/A) | 1700 | implementation | 170 |
| [A polyline](implementation/numbers/a-polyline/main.tz) | [171/H](https://codeforces.com/problemset/problem/171/H) | 1700 | *special, implementation | 50 |
| [Big Data](implementation/numbers/big-data/main.tz) | [409/D](https://codeforces.com/problemset/problem/409/D) | 1700 | *special | 16 |
| [Kicker](implementation/numbers/kicker/main.tz) | [411/C](https://codeforces.com/problemset/problem/411/C) | 1700 | *special, implementation | 67 |
| [Numbers Joke](implementation/numbers/numbers-joke/main.tz) | [784/A](https://codeforces.com/problemset/problem/784/A) | 1700 | *special | 30 |
| [000001](implementation/numbers/000001/main.tz) | [409/F](https://codeforces.com/problemset/problem/409/F) | 1900 | *special | 64 |
| [Da Vinci Powers](implementation/numbers/da-vinci-powers/main.tz) | [656/A](https://codeforces.com/problemset/problem/656/A) | 1900 | *special | 36 |
| [Kids' Riddle](implementation/numbers/kids-riddle/main.tz) | [784/B](https://codeforces.com/problemset/problem/784/B) | 2000 | *special | 30 |
| [Shifting](implementation/numbers/shifting/main.tz) | [286/B](https://codeforces.com/problemset/problem/286/B) | 2200 | implementation | 16 |

### Combinatorics: counting

Folder `combinatorics/counting`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Pasha and Stick](combinatorics/counting/pasha-and-stick/main.tz) | [610/A](https://codeforces.com/problemset/problem/610/A) | 1000 | combinatorics, math | 76 |
| [Special Task](combinatorics/counting/special-task/main.tz) | [316/A1](https://codeforces.com/problemset/problem/316/A1) | 1100 | greedy | 40 |
| [Tavas and SaDDas](combinatorics/counting/tavas-and-saddas/main.tz) | [535/B](https://codeforces.com/problemset/problem/535/B) | 1100 | bitmasks, brute force, combinatorics, implementation | 33 |
| [Star](combinatorics/counting/star/main.tz) | [171/B](https://codeforces.com/problemset/problem/171/B) | 1300 | *special, combinatorics | 40 |
| [Not Wool Sequences](combinatorics/counting/not-wool-sequences/main.tz) | [238/A](https://codeforces.com/problemset/problem/238/A) | 1300 | constructive algorithms, math | 43 |
| [Random Teams](combinatorics/counting/random-teams/main.tz) | [478/B](https://codeforces.com/problemset/problem/478/B) | 1300 | combinatorics, constructive algorithms, greedy, math | 26 |
| [Chocolate](combinatorics/counting/chocolate/main.tz) | [617/B](https://codeforces.com/problemset/problem/617/B) | 1300 | combinatorics | 26 |
| [Tiles](combinatorics/counting/tiles/main.tz) | [1178/C](https://codeforces.com/problemset/problem/1178/C) | 1300 | combinatorics, greedy, math | 18 |
| [Permutations](combinatorics/counting/permutations/main.tz) | [124/B](https://codeforces.com/problemset/problem/124/B) | 1400 | brute force, combinatorics, implementation | 128 |
| [The World is a Theatre](combinatorics/counting/the-world-is-a-theatre/main.tz) | [131/C](https://codeforces.com/problemset/problem/131/C) | 1400 | combinatorics, math | 39 |
| [Polo the Penguin and Houses](combinatorics/counting/polo-the-penguin-and-houses/main.tz) | [288/B](https://codeforces.com/problemset/problem/288/B) | 1500 | combinatorics | 30 |
| [Kolya and Tanya](combinatorics/counting/kolya-and-tanya/main.tz) | [584/B](https://codeforces.com/problemset/problem/584/B) | 1500 | combinatorics | 42 |
| [Alice and the List of Presents](combinatorics/counting/alice-and-the-list-of-presents/main.tz) | [1236/B](https://codeforces.com/problemset/problem/1236/B) | 1500 | combinatorics, math | 90 |
| [Binary Search](combinatorics/counting/binary-search/main.tz) | [1436/C](https://codeforces.com/problemset/problem/1436/C) | 1500 | binary search, combinatorics | 80 |
| [Quantity of Strings](combinatorics/counting/quantity-of-strings/main.tz) | [150/B](https://codeforces.com/problemset/problem/150/B) | 1600 | combinatorics, dfs and similar, graphs, math | 70 |
| [Malek Dance Club](combinatorics/counting/malek-dance-club/main.tz) | [319/A](https://codeforces.com/problemset/problem/319/A) | 1600 | combinatorics, math | 29 |
| [Ciel and Flowers](combinatorics/counting/ciel-and-flowers/main.tz) | [322/B](https://codeforces.com/problemset/problem/322/B) | 1600 | combinatorics, math | 40 |
| [Challenge Pennants](combinatorics/counting/challenge-pennants/main.tz) | [630/G](https://codeforces.com/problemset/problem/630/G) | 1600 | combinatorics, math | 15 |
| [Tennis Championship](combinatorics/counting/tennis-championship/main.tz) | [735/C](https://codeforces.com/problemset/problem/735/C) | 1600 | combinatorics, constructive algorithms, greedy, math | 63 |
| [New Year and Permutation](combinatorics/counting/new-year-and-permutation/main.tz) | [1284/C](https://codeforces.com/problemset/problem/1284/C) | 1600 | combinatorics, math | 40 |
| [Mike and Chocolate Thieves](combinatorics/counting/mike-and-chocolate-thieves/main.tz) | [689/C](https://codeforces.com/problemset/problem/689/C) | 1700 | binary search, combinatorics, math | 54 |
| [Beautiful Numbers](combinatorics/counting/beautiful-numbers/main.tz) | [300/C](https://codeforces.com/problemset/problem/300/C) | 1800 | brute force, combinatorics | 32 |
| [The Wall (medium)](combinatorics/counting/the-wall-medium/main.tz) | [690/D2](https://codeforces.com/problemset/problem/690/D2) | 1800 | combinatorics | 22 |
| [Ralph And His Magic Field](combinatorics/counting/ralph-and-his-magic-field/main.tz) | [894/B](https://codeforces.com/problemset/problem/894/B) | 1800 | combinatorics, constructive algorithms, math, number theory | 29 |
| [Bus Number](combinatorics/counting/bus-number/main.tz) | [991/E](https://codeforces.com/problemset/problem/991/E) | 1800 | brute force, combinatorics, math | 61 |
| [Array](combinatorics/counting/array/main.tz) | [57/C](https://codeforces.com/problemset/problem/57/C) | 1900 | combinatorics, math | 54 |
| [Lucky Permutation](combinatorics/counting/lucky-permutation-121-c/main.tz) | [121/C](https://codeforces.com/problemset/problem/121/C) | 1900 | brute force, combinatorics, number theory | 64 |
| [Kyoya and Permutation](combinatorics/counting/kyoya-and-permutation/main.tz) | [553/B](https://codeforces.com/problemset/problem/553/B) | 1900 | binary search, combinatorics, constructive algorithms, greedy, implementation, math | 65 |
| [Playing with Superglue](combinatorics/counting/playing-with-superglue/main.tz) | [176/C](https://codeforces.com/problemset/problem/176/C) | 2000 | combinatorics, constructive algorithms | 119 |
| [Maxim and Matrix](combinatorics/counting/maxim-and-matrix/main.tz) | [261/C](https://codeforces.com/problemset/problem/261/C) | 2000 | constructive algorithms, dp, math | 45 |
| [Modular Stability](combinatorics/counting/modular-stability/main.tz) | [1359/E](https://codeforces.com/problemset/problem/1359/E) | 2000 | combinatorics, math, number theory | 15 |
| [Narrow Paths](combinatorics/counting/narrow-paths/main.tz) | [1958/F](https://codeforces.com/problemset/problem/1958/F) | 2000 | *special, combinatorics | 14 |
| [White, Black and White Again](combinatorics/counting/white-black-and-white-again/main.tz) | [306/C](https://codeforces.com/problemset/problem/306/C) | 2100 | combinatorics, number theory | 31 |
| [Vasily the Bear and Beautiful Strings](combinatorics/counting/vasily-the-bear-and-beautiful-strings/main.tz) | [336/D](https://codeforces.com/problemset/problem/336/D) | 2100 | combinatorics, math, number theory | 94 |
| [GukiZ and Binary Operations](combinatorics/counting/gukiz-and-binary-operations/program.tz) | [551/D](https://codeforces.com/problemset/problem/551/D) | 2100 | combinatorics | 70 |
| [Lengthening Sticks](combinatorics/counting/lengthening-sticks/main.tz) | [571/A](https://codeforces.com/problemset/problem/571/A) | 2100 | combinatorics, implementation, math | 43 |
| [Height All the Same](combinatorics/counting/height-all-the-same/main.tz) | [1332/E](https://codeforces.com/problemset/problem/1332/E) | 2100 | combinatorics, constructive algorithms, math, matrices | 58 |
| [Carry Bit](combinatorics/counting/carry-bit/main.tz) | [1761/D](https://codeforces.com/problemset/problem/1761/D) | 2100 | combinatorics, math | 43 |
| [Happy Sets](combinatorics/counting/happy-sets/main.tz) | [1866/H](https://codeforces.com/problemset/problem/1866/H) | 2100 | combinatorics | 20 |
| [Product transformation](combinatorics/counting/product-transformation/main.tz) | [852/F](https://codeforces.com/problemset/problem/852/F) | 2200 | combinatorics, math, number theory | 9 |
| [Devu and Flowers](combinatorics/counting/devu-and-flowers/main.tz) | [451/E](https://codeforces.com/problemset/problem/451/E) | 2300 | bitmasks, combinatorics, number theory | 72 |
| [LCM Sum (easy version)](combinatorics/counting/lcm-sum-easy-version/main.tz) | [1712/E1](https://codeforces.com/problemset/problem/1712/E1) | 2300 | binary search, brute force, combinatorics, math, number theory, two pointers | 17 |
| [Partial Sorting](combinatorics/counting/partial-sorting/main.tz) | [1768/E](https://codeforces.com/problemset/problem/1768/E) | 2300 | combinatorics, math, number theory | 45 |
| [Sky Full of Stars](combinatorics/counting/sky-full-of-stars/main.tz) | [997/C](https://codeforces.com/problemset/problem/997/C) | 2500 | combinatorics, math | 42 |
| [Omkar and Akmar](combinatorics/counting/omkar-and-akmar/main.tz) | [1536/F](https://codeforces.com/problemset/problem/1536/F) | 2600 | chinese remainder theorem, combinatorics, constructive algorithms, fft, games, geometry, math, meet-in-the-middle, string suffix structures | 86 |
| [Sleeping](combinatorics/counting/sleeping/main.tz) | [113/E](https://codeforces.com/problemset/problem/113/E) | 2700 | combinatorics, implementation, math | 50 |
| [Ever-Hungry Krakozyabra](combinatorics/counting/ever-hungry-krakozyabra/main.tz) | [833/C](https://codeforces.com/problemset/problem/833/C) | 2700 | brute force, combinatorics, greedy, math | 82 |
| [Airplane Arrangements](combinatorics/counting/airplane-arrangements/main.tz) | [838/D](https://codeforces.com/problemset/problem/838/D) | 2700 | math, number theory | 65 |
| [Matrix Rank (Easy Version)](combinatorics/counting/matrix-rank-easy-version/main.tz) | [1916/H1](https://codeforces.com/problemset/problem/1916/H1) | 2700 | brute force, combinatorics, dp, math, matrices | 11 |
| [Matrix Rank (Hard Version)](combinatorics/counting/matrix-rank-hard-version/main.tz) | [1916/H2](https://codeforces.com/problemset/problem/1916/H2) | 2700 | combinatorics, dp, math, matrices, string suffix structures | 5 |
| [Festival Organization](combinatorics/counting/festival-organization/main.tz) | [717/A](https://codeforces.com/problemset/problem/717/A) | 2900 | combinatorics, math, number theory | 80 |
| [Nephren Runs a Cinema](combinatorics/counting/nephren-runs-a-cinema/main.tz) | [896/D](https://codeforces.com/problemset/problem/896/D) | 2900 | chinese remainder theorem, combinatorics, math, number theory | 56 |
| [A Creative Cutout](combinatorics/counting/a-creative-cutout/main.tz) | [933/D](https://codeforces.com/problemset/problem/933/D) | 2900 | brute force, combinatorics, math | 53 |
| [Weak Subsequence](combinatorics/counting/weak-subsequence/main.tz) | [135/E](https://codeforces.com/problemset/problem/135/E) | 3000 | combinatorics | 101 |
| [Minimums or Medians](combinatorics/counting/minimums-or-medians/main.tz) | [1784/F](https://codeforces.com/problemset/problem/1784/F) | 3400 | - | 95 |

### Combinatorics: with DP

Folder `combinatorics/with-dp`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Mashmokh and ACM](combinatorics/with-dp/mashmokh-and-acm/main.tz) | [414/B](https://codeforces.com/problemset/problem/414/B) | 1400 | combinatorics, dp, number theory | 65 |
| [Little Elephant and Interval](combinatorics/with-dp/little-elephant-and-interval/main.tz) | [204/A](https://codeforces.com/problemset/problem/204/A) | 1500 | binary search, combinatorics, dp | 62 |
| [Colorful Bricks](combinatorics/with-dp/colorful-bricks/main.tz) | [1081/C](https://codeforces.com/problemset/problem/1081/C) | 1500 | combinatorics, dp, math | 47 |
| [Ayoub and Lost Array](combinatorics/with-dp/ayoub-and-lost-array/main.tz) | [1105/C](https://codeforces.com/problemset/problem/1105/C) | 1500 | combinatorics, dp, math | 32 |
| [Playoff](combinatorics/with-dp/playoff/main.tz) | [1767/D](https://codeforces.com/problemset/problem/1767/D) | 1500 | combinatorics, constructive algorithms, dp, greedy, math | 26 |
| [Almost Identity Permutations](combinatorics/with-dp/almost-identity-permutations/main.tz) | [888/D](https://codeforces.com/problemset/problem/888/D) | 1600 | combinatorics, dp, math | 25 |
| [Robbers' watch](combinatorics/with-dp/robbers-watch/main.tz) | [685/A](https://codeforces.com/problemset/problem/685/A) | 1700 | brute force, combinatorics, dp, math | 39 |
| [New Year and the Permutation Concatenation](combinatorics/with-dp/new-year-and-the-permutation-concatenation/main.tz) | [1091/D](https://codeforces.com/problemset/problem/1091/D) | 1700 | combinatorics, dp, math | 30 |
| [Ivan the Fool and the Probability Theory](combinatorics/with-dp/ivan-the-fool-and-the-probability-theory/main.tz) | [1239/A](https://codeforces.com/problemset/problem/1239/A) | 1700 | combinatorics, dp, math | 28 |
| [Moamen and XOR](combinatorics/with-dp/moamen-and-xor/main.tz) | [1557/C](https://codeforces.com/problemset/problem/1557/C) | 1700 | bitmasks, combinatorics, dp, math, matrices | 61 |
| [Bots](combinatorics/with-dp/bots/main.tz) | [575/H](https://codeforces.com/problemset/problem/575/H) | 1800 | combinatorics, dp, math, number theory | 20 |
| [The Intriguing Obsession](combinatorics/with-dp/the-intriguing-obsession/main.tz) | [869/C](https://codeforces.com/problemset/problem/869/C) | 1800 | combinatorics, dp, math | 30 |
| [Count The Blocks](combinatorics/with-dp/count-the-blocks/main.tz) | [1327/E](https://codeforces.com/problemset/problem/1327/E) | 1800 | combinatorics, dp, math | 16 |
| [Numbers](combinatorics/with-dp/numbers-213-b/main.tz) | [213/B](https://codeforces.com/problemset/problem/213/B) | 1900 | combinatorics, dp | 91 |
| [Table](combinatorics/with-dp/table/main.tz) | [232/B](https://codeforces.com/problemset/problem/232/B) | 1900 | bitmasks, combinatorics, dp, math | 112 |
| [Little Elephant and Elections](combinatorics/with-dp/little-elephant-and-elections/main.tz) | [258/B](https://codeforces.com/problemset/problem/258/B) | 1900 | brute force, combinatorics, dp | 30 |
| [Permutation Sum](combinatorics/with-dp/permutation-sum/main.tz) | [285/D](https://codeforces.com/problemset/problem/285/D) | 1900 | bitmasks, combinatorics, dp, implementation, meet-in-the-middle | 16 |
| [Riding in a Lift](combinatorics/with-dp/riding-in-a-lift/main.tz) | [479/E](https://codeforces.com/problemset/problem/479/E) | 1900 | combinatorics, dp | 69 |
| [Symmetric and Transitive](combinatorics/with-dp/symmetric-and-transitive/main.tz) | [568/B](https://codeforces.com/problemset/problem/568/B) | 1900 | combinatorics, dp, math | 32 |
| [Games with Rectangle](combinatorics/with-dp/games-with-rectangle/main.tz) | [128/C](https://codeforces.com/problemset/problem/128/C) | 2000 | combinatorics, dp | 50 |
| [Roman and Numbers](combinatorics/with-dp/roman-and-numbers/main.tz) | [401/D](https://codeforces.com/problemset/problem/401/D) | 2000 | bitmasks, brute force, combinatorics, dp, number theory | 81 |
| [Unusual Sequences](combinatorics/with-dp/unusual-sequences/main.tz) | [900/D](https://codeforces.com/problemset/problem/900/D) | 2000 | bitmasks, combinatorics, dp, math, number theory | 25 |
| [Roman Digits](combinatorics/with-dp/roman-digits/main.tz) | [997/B](https://codeforces.com/problemset/problem/997/B) | 2000 | brute force, combinatorics, dp, greedy, math | 42 |
| [Doremy's Pegging Game](combinatorics/with-dp/doremys-pegging-game/main.tz) | [1764/D](https://codeforces.com/problemset/problem/1764/D) | 2000 | combinatorics, dp, math | 44 |
| [Periodical Numbers](combinatorics/with-dp/periodical-numbers/main.tz) | [215/E](https://codeforces.com/problemset/problem/215/E) | 2100 | combinatorics, dp, number theory | 47 |
| [Inverse Coloring](combinatorics/with-dp/inverse-coloring/main.tz) | [1027/E](https://codeforces.com/problemset/problem/1027/E) | 2100 | combinatorics, dp, math | 41 |
| [Playlist for Polycarp (easy version)](combinatorics/with-dp/playlist-for-polycarp-easy-version/main.tz) | [1185/G1](https://codeforces.com/problemset/problem/1185/G1) | 2100 | bitmasks, combinatorics, dp | 109 |
| [Common Number](combinatorics/with-dp/common-number/main.tz) | [1271/E](https://codeforces.com/problemset/problem/1271/E) | 2100 | binary search, combinatorics, dp, math | 101 |
| [Arena](combinatorics/with-dp/arena/main.tz) | [1606/E](https://codeforces.com/problemset/problem/1606/E) | 2100 | combinatorics, dp, math | 87 |
| [Memory and Scores](combinatorics/with-dp/memory-and-scores/main.tz) | [712/D](https://codeforces.com/problemset/problem/712/D) | 2200 | combinatorics, dp, math | 67 |
| [Minibuses on Venus (easy version)](combinatorics/with-dp/minibuses-on-venus-easy-version/main.tz) | [1808/E1](https://codeforces.com/problemset/problem/1808/E1) | 2200 | combinatorics, divide and conquer, dp | 62 |
| [Combinatorics Problem](combinatorics/with-dp/combinatorics-problem/main.tz) | [1832/E](https://codeforces.com/problemset/problem/1832/E) | 2200 | brute force, combinatorics, dp | 21 |
| [Petya and Coloring](combinatorics/with-dp/petya-and-coloring/main.tz) | [111/D](https://codeforces.com/problemset/problem/111/D) | 2300 | combinatorics, dp | 41 |
| [Axis Walking](combinatorics/with-dp/axis-walking/main.tz) | [327/E](https://codeforces.com/problemset/problem/327/E) | 2300 | bitmasks, combinatorics, constructive algorithms, dp, meet-in-the-middle | 50 |
| [Segment Sum](combinatorics/with-dp/segment-sum/main.tz) | [1073/E](https://codeforces.com/problemset/problem/1073/E) | 2300 | bitmasks, combinatorics, dp, math | 65 |
| [Natasha, Sasha and the Prefix Sums](combinatorics/with-dp/natasha-sasha-and-the-prefix-sums/main.tz) | [1204/E](https://codeforces.com/problemset/problem/1204/E) | 2300 | combinatorics, dp, math, number theory | 36 |
| [Another Filling the Grid](combinatorics/with-dp/another-filling-the-grid/main.tz) | [1228/E](https://codeforces.com/problemset/problem/1228/E) | 2300 | combinatorics, dp, math | 33 |
| [Sheet Music](combinatorics/with-dp/sheet-music/main.tz) | [2041/H](https://codeforces.com/problemset/problem/2041/H) | 2300 | combinatorics, dp, math | 17 |
| [Greg and Caves](combinatorics/with-dp/greg-and-caves/main.tz) | [295/D](https://codeforces.com/problemset/problem/295/D) | 2400 | combinatorics, dp | 33 |
| [Maximum Element](combinatorics/with-dp/maximum-element/main.tz) | [886/E](https://codeforces.com/problemset/problem/886/E) | 2400 | combinatorics, dp, math | 41 |
| [Team Work](combinatorics/with-dp/team-work/main.tz) | [932/E](https://codeforces.com/problemset/problem/932/E) | 2400 | combinatorics, dp, math | 50 |
| [Fibonacci String Subsequences](combinatorics/with-dp/fibonacci-string-subsequences/main.tz) | [946/F](https://codeforces.com/problemset/problem/946/F) | 2400 | combinatorics, dp, matrices | 58 |
| [Jee, You See?](combinatorics/with-dp/jee-you-see/main.tz) | [1670/F](https://codeforces.com/problemset/problem/1670/F) | 2400 | bitmasks, combinatorics, dp | 52 |
| [Wooden Spoon](combinatorics/with-dp/wooden-spoon/main.tz) | [1784/D](https://codeforces.com/problemset/problem/1784/D) | 2400 | combinatorics, dp | 10 |
| [Igor and Interesting Numbers](combinatorics/with-dp/igor-and-interesting-numbers/main.tz) | [747/F](https://codeforces.com/problemset/problem/747/F) | 2500 | brute force, combinatorics, dp, math | 102 |
| [Ehab and the Expected GCD Problem](combinatorics/with-dp/ehab-and-the-expected-gcd-problem/main.tz) | [1174/E](https://codeforces.com/problemset/problem/1174/E) | 2500 | combinatorics, dp, math, number theory | 70 |
| [Baby Ehab Plays with Permutations](combinatorics/with-dp/baby-ehab-plays-with-permutations/main.tz) | [1516/E](https://codeforces.com/problemset/problem/1516/E) | 2500 | combinatorics, dp, math | 35 |
| [Minibuses on Venus (medium version)](combinatorics/with-dp/minibuses-on-venus-medium-version/main.tz) | [1808/E2](https://codeforces.com/problemset/problem/1808/E2) | 2500 | combinatorics, divide and conquer, dp, matrices | 88 |
| [Triangles](combinatorics/with-dp/triangles/main.tz) | [15/E](https://codeforces.com/problemset/problem/15/E) | 2600 | combinatorics, dp | 60 |
| [Number Challenge](combinatorics/with-dp/number-challenge/main.tz) | [235/E](https://codeforces.com/problemset/problem/235/E) | 2600 | combinatorics, dp, implementation, math, number theory | 102 |
| [Positions in Permutations](combinatorics/with-dp/positions-in-permutations/main.tz) | [285/E](https://codeforces.com/problemset/problem/285/E) | 2600 | combinatorics, dp, math | 49 |
| [Playlist for Polycarp (hard version)](combinatorics/with-dp/playlist-for-polycarp-hard-version/main.tz) | [1185/G2](https://codeforces.com/problemset/problem/1185/G2) | 2600 | combinatorics, dp | 105 |
| [Vasily the Bear and Painting Square](combinatorics/with-dp/vasily-the-bear-and-painting-square/main.tz) | [336/E](https://codeforces.com/problemset/problem/336/E) | 2700 | bitmasks, combinatorics, dp, implementation | 50 |
| [Sereja and Intervals](combinatorics/with-dp/sereja-and-intervals/main.tz) | [367/E](https://codeforces.com/problemset/problem/367/E) | 2700 | combinatorics, dp | 45 |
| [Chips on a Line](combinatorics/with-dp/chips-on-a-line/main.tz) | [1997/F](https://codeforces.com/problemset/problem/1997/F) | 2700 | brute force, combinatorics, dp, greedy, math | 20 |
| [Minibuses on Venus (hard version)](combinatorics/with-dp/minibuses-on-venus-hard-version/main.tz) | [1808/E3](https://codeforces.com/problemset/problem/1808/E3) | 2800 | brute force, combinatorics, dp, math | 95 |
| [PalindORme](combinatorics/with-dp/palindorme/main.tz) | [1605/F](https://codeforces.com/problemset/problem/1605/F) | 2900 | combinatorics, dp | 80 |
| [2-Coloring](combinatorics/with-dp/2-coloring/main.tz) | [1503/E](https://codeforces.com/problemset/problem/1503/E) | 3100 | combinatorics, dp, math | 50 |
| [Koxia and Sequence](combinatorics/with-dp/koxia-and-sequence/main.tz) | [1770/F](https://codeforces.com/problemset/problem/1770/F) | 3100 | bitmasks, combinatorics, dp, math, number theory | 28 |
| [Unique Strings](combinatorics/with-dp/unique-strings/main.tz) | [1954/F](https://codeforces.com/problemset/problem/1954/F) | 3100 | combinatorics, dp, math | 86 |
| [A Perfect Problem](combinatorics/with-dp/a-perfect-problem/main.tz) | [1603/E](https://codeforces.com/problemset/problem/1603/E) | 3200 | combinatorics, dp, math | 52 |
| [Nora's Toy Boxes](combinatorics/with-dp/noras-toy-boxes/main.tz) | [1292/F](https://codeforces.com/problemset/problem/1292/F) | 3500 | bitmasks, combinatorics, dp | 50 |

### Combinatorics: polynomials and probability

Folder `combinatorics/polynomials-and-probability`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Die Roll](combinatorics/polynomials-and-probability/die-roll/main.tz) | [9/A](https://codeforces.com/problemset/problem/9/A) | 800 | math, probabilities | 36 |
| [Bubble Strike](combinatorics/polynomials-and-probability/bubble-strike/main.tz) | [1599/C](https://codeforces.com/problemset/problem/1599/C) | 2000 | combinatorics, math, probabilities, ternary search | 36 |
| [New Year and Arbitrary Arrangement](combinatorics/polynomials-and-probability/new-year-and-arbitrary-arrangement/main.tz) | [908/D](https://codeforces.com/problemset/problem/908/D) | 2200 | dp, math, probabilities | 24 |
| [Makoto and a Blackboard](combinatorics/polynomials-and-probability/makoto-and-a-blackboard/main.tz) | [1097/D](https://codeforces.com/problemset/problem/1097/D) | 2200 | dp, math, number theory, probabilities | 44 |
| [Card Game](combinatorics/polynomials-and-probability/card-game-2025-e/main.tz) | [2025/E](https://codeforces.com/problemset/problem/2025/E) | 2200 | combinatorics, dp, fft, greedy, math | 51 |
| [DZY Loves FFT](combinatorics/polynomials-and-probability/dzy-loves-fft/main.tz) | [444/B](https://codeforces.com/problemset/problem/444/B) | 2300 | probabilities | 8 |
| [ZS and The Birthday Paradox](combinatorics/polynomials-and-probability/zs-and-the-birthday-paradox/main.tz) | [711/E](https://codeforces.com/problemset/problem/711/E) | 2300 | math, number theory, probabilities | 139 |
| [Barrels and boxes](combinatorics/polynomials-and-probability/barrels-and-boxes/main.tz) | [768/F](https://codeforces.com/problemset/problem/768/F) | 2300 | brute force, combinatorics, math, number theory, probabilities | 72 |
| [Steps to One](combinatorics/polynomials-and-probability/steps-to-one/main.tz) | [1139/D](https://codeforces.com/problemset/problem/1139/D) | 2300 | dp, math, number theory, probabilities | 109 |
| [Sonya and Informatics](combinatorics/polynomials-and-probability/sonya-and-informatics/main.tz) | [1151/F](https://codeforces.com/problemset/problem/1151/F) | 2300 | combinatorics, dp, matrices, probabilities | 77 |
| [Nauuo and Pictures (easy version)](combinatorics/polynomials-and-probability/nauuo-and-pictures-easy-version/main.tz) | [1172/C1](https://codeforces.com/problemset/problem/1172/C1) | 2300 | dp, probabilities | 75 |
| [Placing Rooks](combinatorics/polynomials-and-probability/placing-rooks/main.tz) | [1342/E](https://codeforces.com/problemset/problem/1342/E) | 2300 | combinatorics, fft, math | 34 |
| [Robot Cleaner Revisit](combinatorics/polynomials-and-probability/robot-cleaner-revisit/main.tz) | [1623/D](https://codeforces.com/problemset/problem/1623/D) | 2300 | implementation, math, probabilities | 78 |
| [Abnormal Permutation Pairs (easy version)](combinatorics/polynomials-and-probability/abnormal-permutation-pairs-easy-version/main.tz) | [1542/E1](https://codeforces.com/problemset/problem/1542/E1) | 2400 | combinatorics, dp, fft, math | 56 |
| [The Top Scorer](combinatorics/polynomials-and-probability/the-top-scorer/main.tz) | [1096/E](https://codeforces.com/problemset/problem/1096/E) | 2500 | combinatorics, dp, math, probabilities | 23 |
| [Function Sum](combinatorics/polynomials-and-probability/function-sum/main.tz) | [1731/F](https://codeforces.com/problemset/problem/1731/F) | 2500 | brute force, combinatorics, dp, fft, math | 93 |
| [Serval and Bonus Problem](combinatorics/polynomials-and-probability/serval-and-bonus-problem/main.tz) | [1153/F](https://codeforces.com/problemset/problem/1153/F) | 2600 | combinatorics, dp, math, probabilities | 60 |
| [Crypto Lights](combinatorics/polynomials-and-probability/crypto-lights/main.tz) | [1523/E](https://codeforces.com/problemset/problem/1523/E) | 2600 | combinatorics, dp, math, probabilities | 57 |
| [Card Guessing](combinatorics/polynomials-and-probability/card-guessing/main.tz) | [1765/C](https://codeforces.com/problemset/problem/1765/C) | 2600 | combinatorics, dp, probabilities | 60 |
| [Timber](combinatorics/polynomials-and-probability/timber/main.tz) | [1821/F](https://codeforces.com/problemset/problem/1821/F) | 2600 | combinatorics, dp, fft, math | 99 |
| [String Counting](combinatorics/polynomials-and-probability/string-counting/main.tz) | [1487/G](https://codeforces.com/problemset/problem/1487/G) | 2700 | combinatorics, dp, fft, math | 15 |
| [Abnormal Permutation Pairs (hard version)](combinatorics/polynomials-and-probability/abnormal-permutation-pairs-hard-version/main.tz) | [1542/E2](https://codeforces.com/problemset/problem/1542/E2) | 2700 | combinatorics, dp, fft, math | 84 |
| [Bandit Blues](combinatorics/polynomials-and-probability/bandit-blues/main.tz) | [960/G](https://codeforces.com/problemset/problem/960/G) | 2900 | combinatorics, dp, fft, math | 74 |
| [Basis](combinatorics/polynomials-and-probability/basis/main.tz) | [1644/F](https://codeforces.com/problemset/problem/1644/F) | 2900 | combinatorics, fft, math, number theory | 17 |
| [ZS Shuffles Cards](combinatorics/polynomials-and-probability/zs-shuffles-cards/main.tz) | [1392/H](https://codeforces.com/problemset/problem/1392/H) | 3000 | combinatorics, dp, math, probabilities | 25 |
| [Centroid Probabilities](combinatorics/polynomials-and-probability/centroid-probabilities/main.tz) | [1667/E](https://codeforces.com/problemset/problem/1667/E) | 3000 | combinatorics, dp, fft, math | 15 |
| [Marek and Matching (easy version)](combinatorics/polynomials-and-probability/marek-and-matching-easy-version/main.tz) | [1210/F1](https://codeforces.com/problemset/problem/1210/F1) | 3100 | brute force, probabilities | 28 |
| [Slime and Sequences (Easy Version)](combinatorics/polynomials-and-probability/slime-and-sequences-easy-version/main.tz) | [1349/F1](https://codeforces.com/problemset/problem/1349/F1) | 3100 | dp, fft, math | 22 |
| [INOI Final Contests](combinatorics/polynomials-and-probability/inoi-final-contests/main.tz) | [1439/D](https://codeforces.com/problemset/problem/1439/D) | 3100 | combinatorics, dp, fft | 28 |
| [PolandBall and Many Other Balls](combinatorics/polynomials-and-probability/polandball-and-many-other-balls/main.tz) | [755/G](https://codeforces.com/problemset/problem/755/G) | 3200 | combinatorics, divide and conquer, dp, fft, math, number theory | 10 |
| [Mergesort Strikes Back](combinatorics/polynomials-and-probability/mergesort-strikes-back/main.tz) | [1081/G](https://codeforces.com/problemset/problem/1081/G) | 3200 | math, probabilities | 128 |
| [Marek and Matching (hard version)](combinatorics/polynomials-and-probability/marek-and-matching-hard-version/main.tz) | [1210/F2](https://codeforces.com/problemset/problem/1210/F2) | 3200 | brute force, probabilities | 27 |
| [Game of AI (easy version)](combinatorics/polynomials-and-probability/game-of-ai-easy-version/main.tz) | [1704/H1](https://codeforces.com/problemset/problem/1704/H1) | 3200 | combinatorics, constructive algorithms, dp, fft, math | 20 |
| [Transforming Sequence](combinatorics/polynomials-and-probability/transforming-sequence/main.tz) | [623/E](https://codeforces.com/problemset/problem/623/E) | 3300 | combinatorics, dp, fft, math | 154 |
| [AmShZ Farm](combinatorics/polynomials-and-probability/amshz-farm/main.tz) | [1528/F](https://codeforces.com/problemset/problem/1528/F) | 3300 | combinatorics, fft, math | 21 |
| [Problems for Codeforces](combinatorics/polynomials-and-probability/problems-for-codeforces/main.tz) | [1580/F](https://codeforces.com/problemset/problem/1580/F) | 3300 | combinatorics, fft, math | 45 |
| [Don't Exceed](combinatorics/polynomials-and-probability/dont-exceed/main.tz) | [913/H](https://codeforces.com/problemset/problem/913/H) | 3400 | math, probabilities | 120 |
| [Slime and Sequences (Hard Version)](combinatorics/polynomials-and-probability/slime-and-sequences-hard-version/main.tz) | [1349/F2](https://codeforces.com/problemset/problem/1349/F2) | 3500 | dp, fft, math | 22 |
| [Nezzar and Chocolate Bars](combinatorics/polynomials-and-probability/nezzar-and-chocolate-bars/main.tz) | [1477/F](https://codeforces.com/problemset/problem/1477/F) | 3500 | combinatorics, fft, math, probabilities | 173 |
| [Three Minimums](combinatorics/polynomials-and-probability/three-minimums/main.tz) | [1654/H](https://codeforces.com/problemset/problem/1654/H) | 3500 | combinatorics, constructive algorithms, divide and conquer, dp, fft, math | 25 |
| [Koishi's Unconscious Permutation](combinatorics/polynomials-and-probability/koishis-unconscious-permutation/main.tz) | [1687/F](https://codeforces.com/problemset/problem/1687/F) | 3500 | fft, math | 38 |
| [Game of AI (hard version)](combinatorics/polynomials-and-probability/game-of-ai-hard-version/main.tz) | [1704/H2](https://codeforces.com/problemset/problem/1704/H2) | 3500 | combinatorics, fft, math | 3 |

### Greedy: choice

Folder `greedy/choice`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Anton and Digits](greedy/choice/anton-and-digits/main.tz) | [734/B](https://codeforces.com/problemset/problem/734/B) | 800 | brute force, greedy, implementation, math | 60 |
| [Declined Finalists](greedy/choice/declined-finalists/main.tz) | [859/A](https://codeforces.com/problemset/problem/859/A) | 800 | greedy, implementation | 25 |
| [Friends Meeting](greedy/choice/friends-meeting/main.tz) | [931/A](https://codeforces.com/problemset/problem/931/A) | 800 | brute force, greedy, implementation, math | 40 |
| [Partition](greedy/choice/partition/main.tz) | [946/A](https://codeforces.com/problemset/problem/946/A) | 800 | greedy | 72 |
| [Hit the Lottery](greedy/choice/hit-the-lottery/main.tz) | [996/A](https://codeforces.com/problemset/problem/996/A) | 800 | dp, greedy | 49 |
| [Coins](greedy/choice/coins/main.tz) | [1061/A](https://codeforces.com/problemset/problem/1061/A) | 800 | greedy, implementation, math | 55 |
| [Got Any Grapes?](greedy/choice/got-any-grapes/main.tz) | [1114/A](https://codeforces.com/problemset/problem/1114/A) | 800 | brute force, greedy, implementation | 94 |
| [Another One Bites The Dust](greedy/choice/another-one-bites-the-dust/main.tz) | [1148/A](https://codeforces.com/problemset/problem/1148/A) | 800 | greedy | 57 |
| [Stock Arbitraging](greedy/choice/stock-arbitraging/main.tz) | [1150/A](https://codeforces.com/problemset/problem/1150/A) | 800 | greedy, implementation | 124 |
| [Nauuo and Votes](greedy/choice/nauuo-and-votes/main.tz) | [1173/A](https://codeforces.com/problemset/problem/1173/A) | 800 | greedy | 114 |
| [Suits](greedy/choice/suits/main.tz) | [1271/A](https://codeforces.com/problemset/problem/1271/A) | 800 | brute force, greedy, math | 61 |
| [Magic Numbers](greedy/choice/magic-numbers/main.tz) | [320/A](https://codeforces.com/problemset/problem/320/A) | 900 | brute force, greedy | 47 |
| [Devu, the Singer and Churu, the Joker](greedy/choice/devu-the-singer-and-churu-the-joker/main.tz) | [439/A](https://codeforces.com/problemset/problem/439/A) | 900 | greedy, implementation | 26 |
| [Holidays](greedy/choice/holidays/main.tz) | [670/A](https://codeforces.com/problemset/problem/670/A) | 900 | brute force, constructive algorithms, greedy, math | 198 |
| [Sasha and His Trip](greedy/choice/sasha-and-his-trip/main.tz) | [1113/A](https://codeforces.com/problemset/problem/1113/A) | 900 | dp, greedy, math | 26 |
| [Eating Soup](greedy/choice/eating-soup/main.tz) | [1163/A](https://codeforces.com/problemset/problem/1163/A) | 900 | greedy, math | 54 |
| [Contest for Robots](greedy/choice/contest-for-robots/main.tz) | [1321/A](https://codeforces.com/problemset/problem/1321/A) | 900 | greedy | 29 |
| [Unique Number](greedy/choice/unique-number/main.tz) | [1462/C](https://codeforces.com/problemset/problem/1462/C) | 900 | brute force, greedy, math | 23 |
| [Cableway](greedy/choice/cableway/main.tz) | [90/A](https://codeforces.com/problemset/problem/90/A) | 1000 | greedy, math | 55 |
| [K-Periodic Array](greedy/choice/k-periodic-array/main.tz) | [371/A](https://codeforces.com/problemset/problem/371/A) | 1000 | greedy, implementation, math | 24 |
| [Bear and Raspberry](greedy/choice/bear-and-raspberry/main.tz) | [385/A](https://codeforces.com/problemset/problem/385/A) | 1000 | brute force, greedy, implementation | 32 |
| [Find Amir](greedy/choice/find-amir/main.tz) | [804/A](https://codeforces.com/problemset/problem/804/A) | 1000 | constructive algorithms, greedy, math | 31 |
| [Mahmoud and Ehab and the MEX](greedy/choice/mahmoud-and-ehab-and-the-mex/main.tz) | [862/A](https://codeforces.com/problemset/problem/862/A) | 1000 | greedy, implementation | 39 |
| [Buggy Robot](greedy/choice/buggy-robot/main.tz) | [888/B](https://codeforces.com/problemset/problem/888/B) | 1000 | greedy | 25 |
| [Palindrome Dance](greedy/choice/palindrome-dance/main.tz) | [1040/A](https://codeforces.com/problemset/problem/1040/A) | 1000 | greedy | 53 |
| [Disturbed People](greedy/choice/disturbed-people/main.tz) | [1077/B](https://codeforces.com/problemset/problem/1077/B) | 1000 | greedy | 38 |
| [Chunga-Changa](greedy/choice/chunga-changa/main.tz) | [1181/A](https://codeforces.com/problemset/problem/1181/A) | 1000 | greedy, math | 39 |
| [Little Pigs and Wolves](greedy/choice/little-pigs-and-wolves/main.tz) | [116/B](https://codeforces.com/problemset/problem/116/B) | 1100 | greedy, implementation | 76 |
| [Vasya and the Bus](greedy/choice/vasya-and-the-bus/main.tz) | [190/A](https://codeforces.com/problemset/problem/190/A) | 1100 | greedy, math | 54 |
| [Nuts](greedy/choice/nuts/main.tz) | [402/A](https://codeforces.com/problemset/problem/402/A) | 1100 | greedy, math | 36 |
| [Ilya and Diplomas](greedy/choice/ilya-and-diplomas/main.tz) | [557/A](https://codeforces.com/problemset/problem/557/A) | 1100 | greedy, implementation, math | 56 |
| [Joysticks](greedy/choice/joysticks/main.tz) | [651/A](https://codeforces.com/problemset/problem/651/A) | 1100 | dp, greedy, implementation, math | 39 |
| [Weird Rounding](greedy/choice/weird-rounding/main.tz) | [779/B](https://codeforces.com/problemset/problem/779/B) | 1100 | brute force, greedy | 161 |
| [Quadcopter Competition](greedy/choice/quadcopter-competition/main.tz) | [883/M](https://codeforces.com/problemset/problem/883/M) | 1100 | greedy, math | 100 |
| [Maximum Sum of Digits](greedy/choice/maximum-sum-of-digits/main.tz) | [1060/B](https://codeforces.com/problemset/problem/1060/B) | 1100 | greedy | 68 |
| [Regular Bracket Sequence](greedy/choice/regular-bracket-sequence/main.tz) | [1132/A](https://codeforces.com/problemset/problem/1132/A) | 1100 | greedy, implementation | 173 |
| [Bus Game](greedy/choice/bus-game/main.tz) | [79/A](https://codeforces.com/problemset/problem/79/A) | 1200 | greedy | 99 |
| [Chewbaсca and Number](greedy/choice/chewbaca-and-number/main.tz) | [514/A](https://codeforces.com/problemset/problem/514/A) | 1200 | greedy, implementation | 43 |
| [Bear and Elections](greedy/choice/bear-and-elections/main.tz) | [574/A](https://codeforces.com/problemset/problem/574/A) | 1200 | greedy, implementation | 35 |
| [Mischievous Mess Makers](greedy/choice/mischievous-mess-makers/main.tz) | [645/B](https://codeforces.com/problemset/problem/645/B) | 1200 | greedy, math | 92 |
| [Maximum Number](greedy/choice/maximum-number/main.tz) | [774/C](https://codeforces.com/problemset/problem/774/C) | 1200 | *special, constructive algorithms, greedy, implementation | 13 |
| [Coins](greedy/choice/coins-58-b/main.tz) | [58/B](https://codeforces.com/problemset/problem/58/B) | 1300 | greedy | 50 |
| [A Student's Dream](greedy/choice/a-students-dream/main.tz) | [62/A](https://codeforces.com/problemset/problem/62/A) | 1300 | greedy, math | 60 |
| [A and B and Team Training](greedy/choice/team-training/program.tz) | [519/C](https://codeforces.com/problemset/problem/519/C) | 1300 | greedy | 52 |
| [Packets](greedy/choice/packets/main.tz) | [1037/A](https://codeforces.com/problemset/problem/1037/A) | 1300 | constructive algorithms, greedy, math | 36 |
| [A Prank](greedy/choice/a-prank/main.tz) | [1062/A](https://codeforces.com/problemset/problem/1062/A) | 1300 | greedy, implementation | 99 |
| [Given Length and Sum of Digits...](greedy/choice/given-length-and-sum-of-digits/main.tz) | [489/C](https://codeforces.com/problemset/problem/489/C) | 1400 | dp, greedy, implementation | 65 |
| [Our Tanya is Crying Out Loud](greedy/choice/our-tanya-is-crying-out-loud/main.tz) | [940/B](https://codeforces.com/problemset/problem/940/B) | 1400 | dp, greedy | 58 |
| [Sheldon and Ice Pieces](greedy/choice/sheldon-and-ice-pieces/main.tz) | [328/B](https://codeforces.com/problemset/problem/328/B) | 1500 | greedy | 36 |
| [Bus](greedy/choice/bus/main.tz) | [864/C](https://codeforces.com/problemset/problem/864/C) | 1500 | greedy, implementation, math | 72 |
| [Hobbits' Party](greedy/choice/hobbits-party/main.tz) | [125/C](https://codeforces.com/problemset/problem/125/C) | 1600 | constructive algorithms, greedy | 28 |
| [Secrets](greedy/choice/secrets/main.tz) | [333/A](https://codeforces.com/problemset/problem/333/A) | 1600 | greedy | 28 |
| [Luba And The Ticket](greedy/choice/luba-and-the-ticket/main.tz) | [845/B](https://codeforces.com/problemset/problem/845/B) | 1600 | brute force, greedy, implementation | 145 |
| [Door Frames](greedy/choice/door-frames/main.tz) | [910/B](https://codeforces.com/problemset/problem/910/B) | 1600 | greedy, implementation | 120 |
| [Party Lemonade](greedy/choice/party-lemonade/main.tz) | [913/C](https://codeforces.com/problemset/problem/913/C) | 1600 | bitmasks, dp, greedy | 86 |
| [Remove the Substring (easy version)](greedy/choice/remove-the-substring-easy-version/main.tz) | [1203/D1](https://codeforces.com/problemset/problem/1203/D1) | 1600 | greedy, implementation | 44 |
| [Jzzhu and Chocolate](greedy/choice/jzzhu-and-chocolate/main.tz) | [449/A](https://codeforces.com/problemset/problem/449/A) | 1700 | greedy, math | 92 |
| [Permute Digits](greedy/choice/permute-digits/main.tz) | [915/C](https://codeforces.com/problemset/problem/915/C) | 1700 | dp, greedy | 157 |
| [Help General](greedy/choice/help-general/main.tz) | [142/B](https://codeforces.com/problemset/problem/142/B) | 1800 | constructive algorithms, greedy, implementation | 103 |
| [Table Decorations](greedy/choice/table-decorations/main.tz) | [478/C](https://codeforces.com/problemset/problem/478/C) | 1800 | greedy | 42 |
| [String Coloring (easy version)](greedy/choice/string-coloring/program.tz) | [1296/E1](https://codeforces.com/problemset/problem/1296/E1) | 1800 | dp | 48 |
| [Rock, Paper, Scissors](greedy/choice/rock-paper-scissors-1426-e/main.tz) | [1426/E](https://codeforces.com/problemset/problem/1426/E) | 1800 | brute force, constructive algorithms, flows, greedy, math | 40 |
| [Washer, Dryer, Folder](greedy/choice/washer-dryer-folder/main.tz) | [452/D](https://codeforces.com/problemset/problem/452/D) | 1900 | greedy, implementation | 34 |
| [Game of the Rows](greedy/choice/game-of-the-rows/main.tz) | [839/B](https://codeforces.com/problemset/problem/839/B) | 1900 | brute force, greedy, implementation | 78 |
| [Inna and Pink Pony](greedy/choice/inna-and-pink-pony/main.tz) | [374/A](https://codeforces.com/problemset/problem/374/A) | 2000 | greedy, implementation | 47 |
| [Om Nom and Candies](greedy/choice/om-nom-and-candies/main.tz) | [526/C](https://codeforces.com/problemset/problem/526/C) | 2000 | brute force, greedy, math | 75 |
| [Jamie and Binary Sequence (changed after round)](greedy/choice/jamie-and-binary-sequence-changed-after-round/main.tz) | [916/B](https://codeforces.com/problemset/problem/916/B) | 2000 | bitmasks, greedy, math | 133 |
| [Divisibility by 25](greedy/choice/divisibility-by-25/main.tz) | [988/E](https://codeforces.com/problemset/problem/988/E) | 2100 | brute force, greedy | 52 |
| [Square Tiling](greedy/choice/square-tiling/main.tz) | [432/E](https://codeforces.com/problemset/problem/432/E) | 2300 | constructive algorithms, greedy | 40 |
| [Goats and Wolves](greedy/choice/goats-and-wolves/main.tz) | [45/F](https://codeforces.com/problemset/problem/45/F) | 2500 | greedy | 104 |

### Greedy: sorting

Folder `greedy/sorting`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [The New Year: Meeting Friends](greedy/sorting/the-new-year-meeting-friends/main.tz) | [723/A](https://codeforces.com/problemset/problem/723/A) | 800 | implementation, math, sortings | 48 |
| [Year of University Entrance](greedy/sorting/year-of-university-entrance/main.tz) | [769/A](https://codeforces.com/problemset/problem/769/A) | 800 | *special, implementation, sortings | 45 |
| [Olympiad](greedy/sorting/olympiad/main.tz) | [937/A](https://codeforces.com/problemset/problem/937/A) | 800 | implementation, sortings | 21 |
| [Teams Forming](greedy/sorting/teams-forming/main.tz) | [1092/B](https://codeforces.com/problemset/problem/1092/B) | 800 | sortings | 16 |
| [Paint the Numbers](greedy/sorting/paint-the-numbers/main.tz) | [1209/A](https://codeforces.com/problemset/problem/1209/A) | 800 | greedy, implementation, math | 21 |
| [Destroyer](greedy/sorting/destroyer/main.tz) | [1836/A](https://codeforces.com/problemset/problem/1836/A) | 800 | implementation, sortings | 22 |
| [Burglar and Matches](greedy/sorting/burglar-and-matches/main.tz) | [16/B](https://codeforces.com/problemset/problem/16/B) | 900 | greedy, implementation, sortings | 49 |
| [Sale](greedy/sorting/sale/main.tz) | [34/B](https://codeforces.com/problemset/problem/34/B) | 900 | greedy, sortings | 25 |
| [Business trip](greedy/sorting/business-trip/main.tz) | [149/A](https://codeforces.com/problemset/problem/149/A) | 900 | greedy, implementation, sortings | 39 |
| [Twins](greedy/sorting/twins/main.tz) | [160/A](https://codeforces.com/problemset/problem/160/A) | 900 | greedy, sortings | 29 |
| [Puzzles](greedy/sorting/puzzles/main.tz) | [337/A](https://codeforces.com/problemset/problem/337/A) | 900 | greedy | 18 |
| [Gravity Flip](greedy/sorting/gravity-flip/main.tz) | [405/A](https://codeforces.com/problemset/problem/405/A) | 900 | greedy, implementation, sortings | 32 |
| [Bear and Three Balls](greedy/sorting/bear-and-three-balls/main.tz) | [653/A](https://codeforces.com/problemset/problem/653/A) | 900 | brute force, implementation, sortings | 84 |
| [Getting an A](greedy/sorting/getting-an-a/main.tz) | [991/B](https://codeforces.com/problemset/problem/991/B) | 900 | greedy, sortings | 61 |
| [Stages](greedy/sorting/stages/main.tz) | [1011/A](https://codeforces.com/problemset/problem/1011/A) | 900 | greedy, implementation, sortings | 29 |
| [Generate Login](greedy/sorting/generate-login/main.tz) | [909/A](https://codeforces.com/problemset/problem/909/A) | 1000 | brute force, greedy, sortings | 64 |
| [Yellow Cards](greedy/sorting/yellow-cards/main.tz) | [1215/A](https://codeforces.com/problemset/problem/1215/A) | 1000 | greedy, implementation, math | 44 |
| [Correct Solution?](greedy/sorting/correct-solution/main.tz) | [12/B](https://codeforces.com/problemset/problem/12/B) | 1100 | implementation, sortings | 32 |
| [Unlucky Ticket](greedy/sorting/unlucky-ticket/main.tz) | [160/B](https://codeforces.com/problemset/problem/160/B) | 1100 | greedy, sortings | 55 |
| [Sockets](greedy/sorting/sockets/main.tz) | [257/A](https://codeforces.com/problemset/problem/257/A) | 1100 | greedy, implementation, sortings | 34 |
| [Making a String](greedy/sorting/making-a-string/main.tz) | [624/B](https://codeforces.com/problemset/problem/624/B) | 1100 | greedy, sortings | 57 |
| [Points on the line](greedy/sorting/points-on-the-line/main.tz) | [940/A](https://codeforces.com/problemset/problem/940/A) | 1200 | brute force, greedy, sortings | 35 |
| [Cutting](greedy/sorting/cutting/main.tz) | [998/B](https://codeforces.com/problemset/problem/998/B) | 1200 | dp, greedy, sortings | 34 |
| [Exam in BerSU (easy version)](greedy/sorting/exam-in-bersu-easy-version/main.tz) | [1185/C1](https://codeforces.com/problemset/problem/1185/C1) | 1200 | greedy, sortings | 39 |
| [Difference Row](greedy/sorting/difference-row/main.tz) | [347/A](https://codeforces.com/problemset/problem/347/A) | 1300 | constructive algorithms, implementation, sortings | 16 |
| [Eight Point Sets](greedy/sorting/eight-point-sets/main.tz) | [334/B](https://codeforces.com/problemset/problem/334/B) | 1400 | sortings | 45 |
| [Fox and Box Accumulation](greedy/sorting/fox-and-box-accumulation/main.tz) | [388/A](https://codeforces.com/problemset/problem/388/A) | 1400 | greedy, sortings | 36 |
| [Pasha Maximizes](greedy/sorting/pasha-maximizes/main.tz) | [435/B](https://codeforces.com/problemset/problem/435/B) | 1400 | greedy | 46 |
| [Drazil and Factorial](greedy/sorting/drazil-and-factorial/main.tz) | [515/C](https://codeforces.com/problemset/problem/515/C) | 1400 | greedy, math, sortings | 45 |
| [Kayaking](greedy/sorting/kayaking/main.tz) | [863/B](https://codeforces.com/problemset/problem/863/B) | 1500 | brute force, greedy, sortings | 20 |
| [The Elder Trolls IV: Oblivon](greedy/sorting/the-elder-trolls-iv-oblivon/main.tz) | [73/A](https://codeforces.com/problemset/problem/73/A) | 1600 | greedy, math | 47 |
| [Memory and De-Evolution](greedy/sorting/memory-and-de-evolution/main.tz) | [712/C](https://codeforces.com/problemset/problem/712/C) | 1600 | greedy, math | 76 |
| [Petya's Exams](greedy/sorting/petyas-exams/main.tz) | [978/G](https://codeforces.com/problemset/problem/978/G) | 1700 | greedy, implementation, sortings | 77 |
| [Coffee and Coursework (Easy version)](greedy/sorting/coffee-and-coursework-easy-version/main.tz) | [1118/D1](https://codeforces.com/problemset/problem/1118/D1) | 1700 | brute force, greedy | 26 |
| [Heidi and Library (easy)](greedy/sorting/heidi-and-library-easy/main.tz) | [802/A](https://codeforces.com/problemset/problem/802/A) | 1800 | greedy | 27 |
| [Math Show](greedy/sorting/math-show/main.tz) | [846/B](https://codeforces.com/problemset/problem/846/B) | 1800 | brute force, greedy | 84 |
| [Berland Elections](greedy/sorting/berland-elections/main.tz) | [847/F](https://codeforces.com/problemset/problem/847/F) | 2100 | greedy, sortings | 114 |

### Dynamic programming: plain

Folder `dynamic-programming/plain`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [QAQ](dynamic-programming/plain/qaq/main.tz) | [894/A](https://codeforces.com/problemset/problem/894/A) | 800 | brute force, dp | 43 |
| [Flipping Game](dynamic-programming/plain/flipping-game/main.tz) | [327/A](https://codeforces.com/problemset/problem/327/A) | 1200 | brute force, dp, implementation | 21 |
| [Another Permutation Problem](dynamic-programming/plain/another-permutation-problem/main.tz) | [1859/C](https://codeforces.com/problemset/problem/1859/C) | 1200 | brute force, dp, greedy, math | 15 |
| [Cut Ribbon](dynamic-programming/plain/cut-ribbon/main.tz) | [189/A](https://codeforces.com/problemset/problem/189/A) | 1300 | brute force, dp | 58 |
| [Covered Path](dynamic-programming/plain/covered-path/main.tz) | [534/B](https://codeforces.com/problemset/problem/534/B) | 1400 | dp, greedy, math | 64 |
| [Vacations](dynamic-programming/plain/vacations/main.tz) | [698/A](https://codeforces.com/problemset/problem/698/A) | 1400 | dp | 88 |
| [Bridge Renovation](dynamic-programming/plain/bridge-renovation/main.tz) | [2038/L](https://codeforces.com/problemset/problem/2038/L) | 1400 | brute force, dp, greedy, math, two pointers | 27 |
| [Elimination](dynamic-programming/plain/elimination/main.tz) | [417/A](https://codeforces.com/problemset/problem/417/A) | 1500 | dp, implementation, math | 48 |
| [Bishwock](dynamic-programming/plain/bishwock/main.tz) | [991/D](https://codeforces.com/problemset/problem/991/D) | 1500 | dp, greedy | 72 |
| [Multicolored Marbles](dynamic-programming/plain/multicolored-marbles/main.tz) | [209/A](https://codeforces.com/problemset/problem/209/A) | 1600 | dp, math | 50 |
| [Phone Number](dynamic-programming/plain/phone-number/main.tz) | [44/H](https://codeforces.com/problemset/problem/44/H) | 1700 | dp | 27 |
| [Buns](dynamic-programming/plain/buns/main.tz) | [106/C](https://codeforces.com/problemset/problem/106/C) | 1700 | dp | 55 |
| [Caesar's Legions](dynamic-programming/plain/caesars-legions/main.tz) | [118/D](https://codeforces.com/problemset/problem/118/D) | 1700 | dp | 38 |
| [Clear Symmetry](dynamic-programming/plain/clear-symmetry/main.tz) | [201/A](https://codeforces.com/problemset/problem/201/A) | 1700 | constructive algorithms, dp, math | 100 |
| [Up the Strip (simplified version)](dynamic-programming/plain/up-the-strip-simplified-version/main.tz) | [1561/D1](https://codeforces.com/problemset/problem/1561/D1) | 1700 | brute force, data structures, dp, math, number theory | 20 |
| [Logo Turtle](dynamic-programming/plain/logo-turtle/main.tz) | [132/C](https://codeforces.com/problemset/problem/132/C) | 1800 | dp | 59 |
| [Garland](dynamic-programming/plain/garland/main.tz) | [1286/A](https://codeforces.com/problemset/problem/1286/A) | 1800 | dp, greedy, sortings | 64 |
| [Divisible by Twenty-Five](dynamic-programming/plain/divisible-by-twenty-five/main.tz) | [1575/D](https://codeforces.com/problemset/problem/1575/D) | 1800 | brute force, dfs and similar, dp | 74 |
| [Игра в Девятку I](dynamic-programming/plain/i/main.tz) | [1769/D1](https://codeforces.com/problemset/problem/1769/D1) | 1800 | *special, brute force, dp | 100 |
| [Camels](dynamic-programming/plain/camels/main.tz) | [14/E](https://codeforces.com/problemset/problem/14/E) | 1900 | dp | 40 |
| [Koa and the Beach (Easy Version)](dynamic-programming/plain/koa-and-the-beach-easy-version/main.tz) | [1384/B1](https://codeforces.com/problemset/problem/1384/B1) | 1900 | brute force, dp, greedy | 31 |
| [Up the Strip](dynamic-programming/plain/up-the-strip/main.tz) | [1558/B](https://codeforces.com/problemset/problem/1558/B) | 1900 | brute force, dp, math, number theory, two pointers | 33 |
| [Red-Green Towers](dynamic-programming/plain/red-green-towers/main.tz) | [478/D](https://codeforces.com/problemset/problem/478/D) | 2000 | dp | 32 |
| [Generate a String](dynamic-programming/plain/generate-a-string/main.tz) | [710/E](https://codeforces.com/problemset/problem/710/E) | 2000 | dfs and similar, dp | 31 |
| [Stepan's Series](dynamic-programming/plain/stepans-series/main.tz) | [774/J](https://codeforces.com/problemset/problem/774/J) | 2000 | *special, dp | 51 |
| [Tanya and Colored Candies](dynamic-programming/plain/tanya-and-colored-candies/main.tz) | [1057/C](https://codeforces.com/problemset/problem/1057/C) | 2000 | *special, dp | 21 |
| [Clear the String](dynamic-programming/plain/clear-the-string/main.tz) | [1132/F](https://codeforces.com/problemset/problem/1132/F) | 2000 | dp | 67 |
| [Chip Move](dynamic-programming/plain/chip-move/main.tz) | [1716/D](https://codeforces.com/problemset/problem/1716/D) | 2000 | brute force, dp, math | 3 |
| [The Wall (hard)](dynamic-programming/plain/the-wall-hard/main.tz) | [690/D3](https://codeforces.com/problemset/problem/690/D3) | 2100 | dp | 27 |
| [The Unbearable Lightness of Weights](dynamic-programming/plain/the-unbearable-lightness-of-weights/main.tz) | [1032/E](https://codeforces.com/problemset/problem/1032/E) | 2100 | dp, math | 31 |
| [Free Market](dynamic-programming/plain/free-market/main.tz) | [364/B](https://codeforces.com/problemset/problem/364/B) | 2200 | dp, greedy | 44 |
| [The Maths Lecture](dynamic-programming/plain/the-maths-lecture/main.tz) | [507/D](https://codeforces.com/problemset/problem/507/D) | 2200 | dp, implementation | 79 |
| [Bear and Tower of Cubes](dynamic-programming/plain/bear-and-tower-of-cubes/main.tz) | [679/B](https://codeforces.com/problemset/problem/679/B) | 2200 | binary search, dp, greedy | 45 |
| [Balanced String](dynamic-programming/plain/balanced-string/main.tz) | [1860/D](https://codeforces.com/problemset/problem/1860/D) | 2200 | dp | 58 |
| [Wall Bars](dynamic-programming/plain/wall-bars/main.tz) | [268/D](https://codeforces.com/problemset/problem/268/D) | 2300 | dp | 18 |
| [PE Lesson](dynamic-programming/plain/pe-lesson/main.tz) | [316/D1](https://codeforces.com/problemset/problem/316/D1) | 2300 | brute force, dp | 15 |
| [Dima and Figure](dynamic-programming/plain/dima-and-figure/main.tz) | [273/D](https://codeforces.com/problemset/problem/273/D) | 2400 | dp | 44 |
| [Kuro and Topological Parity](dynamic-programming/plain/kuro-and-topological-parity/main.tz) | [979/E](https://codeforces.com/problemset/problem/979/E) | 2400 | dp | 89 |
| [Lucky Tickets](dynamic-programming/plain/lucky-tickets/main.tz) | [1096/G](https://codeforces.com/problemset/problem/1096/G) | 2400 | divide and conquer, dp, fft | 114 |
| [FTL](dynamic-programming/plain/ftl/main.tz) | [1743/E](https://codeforces.com/problemset/problem/1743/E) | 2400 | binary search, dp | 70 |
| [Balance](dynamic-programming/plain/balance/main.tz) | [17/C](https://codeforces.com/problemset/problem/17/C) | 2500 | dp | 42 |
| [Sereja and Sets](dynamic-programming/plain/sereja-and-sets/main.tz) | [425/E](https://codeforces.com/problemset/problem/425/E) | 2500 | dp | 29 |
| [Bear and Company](dynamic-programming/plain/bear-and-company/main.tz) | [771/D](https://codeforces.com/problemset/problem/771/D) | 2500 | dp | 73 |
| [Battle Lemmings](dynamic-programming/plain/battle-lemmings/main.tz) | [1420/E](https://codeforces.com/problemset/problem/1420/E) | 2500 | dp, greedy | 26 |
| [Liars and Serge](dynamic-programming/plain/liars-and-serge/main.tz) | [256/D](https://codeforces.com/problemset/problem/256/D) | 2700 | dp | 100 |
| [R3D3’s Summer Adventure](dynamic-programming/plain/r3d3s-summer-adventure/main.tz) | [717/B](https://codeforces.com/problemset/problem/717/B) | 2700 | dp, greedy | 85 |
| [Maxim and Calculator](dynamic-programming/plain/maxim-and-calculator/main.tz) | [261/E](https://codeforces.com/problemset/problem/261/E) | 2800 | brute force, dp, two pointers | 74 |
| [Yaroslav and Arrangements](dynamic-programming/plain/yaroslav-and-arrangements/main.tz) | [301/E](https://codeforces.com/problemset/problem/301/E) | 2800 | dp | 28 |
| [Bears and Juice](dynamic-programming/plain/bears-and-juice/main.tz) | [643/F](https://codeforces.com/problemset/problem/643/F) | 2900 | dp, math, meet-in-the-middle | 33 |
| [Strange Function](dynamic-programming/plain/strange-function/main.tz) | [1310/E](https://codeforces.com/problemset/problem/1310/E) | 2900 | dp | 167 |
| [Lucky Numbers (Easy Version)](dynamic-programming/plain/lucky-numbers-easy-version/main.tz) | [1428/G1](https://codeforces.com/problemset/problem/1428/G1) | 2900 | dp, greedy | 46 |
| [Ones](dynamic-programming/plain/ones/main.tz) | [1487/F](https://codeforces.com/problemset/problem/1487/F) | 2900 | dp, greedy, shortest paths | 82 |
| [Jellyfish and Hack](dynamic-programming/plain/jellyfish-and-hack/main.tz) | [1874/E](https://codeforces.com/problemset/problem/1874/E) | 3000 | dp, math | 102 |
| [Student's Camp](dynamic-programming/plain/students-camp/main.tz) | [708/E](https://codeforces.com/problemset/problem/708/E) | 3100 | dp, math | 67 |

### Dynamic programming: masks and matrices

Folder `dynamic-programming/masks-and-matrices`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Petr and a Combination Lock](dynamic-programming/masks-and-matrices/petr-and-a-combination-lock/main.tz) | [1097/B](https://codeforces.com/problemset/problem/1097/B) | 1200 | bitmasks, brute force, dp | 46 |
| [Tetrahedron](dynamic-programming/masks-and-matrices/tetrahedron/main.tz) | [166/E](https://codeforces.com/problemset/problem/166/E) | 1500 | dp, math, matrices | 36 |
| [Little Girl and Maximum XOR](dynamic-programming/masks-and-matrices/little-girl-and-maximum-xor/main.tz) | [276/D](https://codeforces.com/problemset/problem/276/D) | 1700 | bitmasks, dp, greedy, implementation, math | 61 |
| [XOR Equation](dynamic-programming/masks-and-matrices/xor-equation/main.tz) | [627/A](https://codeforces.com/problemset/problem/627/A) | 1700 | dp, math | 71 |
| [Baby Ehab Partitions Again](dynamic-programming/masks-and-matrices/baby-ehab-partitions-again/main.tz) | [1516/C](https://codeforces.com/problemset/problem/1516/C) | 1700 | bitmasks, constructive algorithms, dp, math | 45 |
| [Once Again...](dynamic-programming/masks-and-matrices/once-again/main.tz) | [582/B](https://codeforces.com/problemset/problem/582/B) | 1900 | constructive algorithms, dp, matrices | 48 |
| [Petya and Spiders](dynamic-programming/masks-and-matrices/petya-and-spiders/main.tz) | [111/C](https://codeforces.com/problemset/problem/111/C) | 2100 | bitmasks, dp, dsu | 165 |
| [Anya and Cubes](dynamic-programming/masks-and-matrices/anya-and-cubes/main.tz) | [525/E](https://codeforces.com/problemset/problem/525/E) | 2100 | binary search, bitmasks, brute force, dp, math, meet-in-the-middle | 102 |
| [Magic Gems](dynamic-programming/masks-and-matrices/magic-gems/main.tz) | [1117/D](https://codeforces.com/problemset/problem/1117/D) | 2100 | dp, math, matrices | 37 |
| [The Minimum Number of Variables](dynamic-programming/masks-and-matrices/the-minimum-number-of-variables/main.tz) | [279/D](https://codeforces.com/problemset/problem/279/D) | 2200 | bitmasks, dp | 70 |
| [Felicity's Big Secret Revealed](dynamic-programming/masks-and-matrices/felicitys-big-secret-revealed/main.tz) | [757/D](https://codeforces.com/problemset/problem/757/D) | 2200 | bitmasks, dp | 104 |
| [Bear in the Field](dynamic-programming/masks-and-matrices/bear-in-the-field/main.tz) | [385/E](https://codeforces.com/problemset/problem/385/E) | 2300 | math, matrices | 50 |
| [Crime Management](dynamic-programming/masks-and-matrices/crime-management/main.tz) | [107/D](https://codeforces.com/problemset/problem/107/D) | 2400 | dp, graphs, matrices | 78 |
| [Hongcow Buys a Deck of Cards](dynamic-programming/masks-and-matrices/hongcow-buys-a-deck-of-cards/main.tz) | [744/C](https://codeforces.com/problemset/problem/744/C) | 2400 | bitmasks, brute force, dp | 294 |
| [Dead Ends](dynamic-programming/masks-and-matrices/dead-ends/main.tz) | [53/E](https://codeforces.com/problemset/problem/53/E) | 2500 | bitmasks, dp | 32 |
| [Flags](dynamic-programming/masks-and-matrices/flags/main.tz) | [93/D](https://codeforces.com/problemset/problem/93/D) | 2500 | dp, math, matrices | 90 |
| [Jeff and Brackets](dynamic-programming/masks-and-matrices/jeff-and-brackets/main.tz) | [351/C](https://codeforces.com/problemset/problem/351/C) | 2500 | dp, matrices | 28 |
| [Wise Men (Easy Version)](dynamic-programming/masks-and-matrices/wise-men-easy-version/main.tz) | [1326/F1](https://codeforces.com/problemset/problem/1326/F1) | 2600 | bitmasks, brute force, dp, meet-in-the-middle | 7 |
| [Formalism for Formalism](dynamic-programming/masks-and-matrices/formalism-for-formalism/main.tz) | [1679/F](https://codeforces.com/problemset/problem/1679/F) | 2600 | bitmasks, dp, math | 22 |
| [Fox and Perfect Sets](dynamic-programming/masks-and-matrices/fox-and-perfect-sets/main.tz) | [388/D](https://codeforces.com/problemset/problem/388/D) | 2700 | math | 55 |
| [Stairs and Lines](dynamic-programming/masks-and-matrices/stairs-and-lines/main.tz) | [498/E](https://codeforces.com/problemset/problem/498/E) | 2700 | dp, matrices | 50 |
| [Another Meme Problem](dynamic-programming/masks-and-matrices/another-meme-problem/main.tz) | [1194/G](https://codeforces.com/problemset/problem/1194/G) | 2700 | dp | 22 |
| [Neko Rules the Catniverse (Small Version)](dynamic-programming/masks-and-matrices/neko-rules-the-catniverse-small-version/main.tz) | [1152/F1](https://codeforces.com/problemset/problem/1152/F1) | 2800 | bitmasks, dp, matrices | 85 |
| [Subsequences Return](dynamic-programming/masks-and-matrices/subsequences-return/main.tz) | [497/E](https://codeforces.com/problemset/problem/497/E) | 2900 | dp, matrices | 60 |
| [Neko Rules the Catniverse (Large Version)](dynamic-programming/masks-and-matrices/neko-rules-the-catniverse-large-version/main.tz) | [1152/F2](https://codeforces.com/problemset/problem/1152/F2) | 3000 | bitmasks, dp, matrices | 160 |
| [Parallel Universes (Hard)](dynamic-programming/masks-and-matrices/parallel-universes-hard/main.tz) | [1184/D2](https://codeforces.com/problemset/problem/1184/D2) | 3100 | math, matrices | 30 |
| [Harry The Potter](dynamic-programming/masks-and-matrices/harry-the-potter/main.tz) | [1286/F](https://codeforces.com/problemset/problem/1286/F) | 3100 | brute force, constructive algorithms, dp, fft, implementation, math | 89 |
| [Max Correct Set](dynamic-programming/masks-and-matrices/max-correct-set/main.tz) | [1463/F](https://codeforces.com/problemset/problem/1463/F) | 3100 | bitmasks, dp, math | 203 |
| [Wise Men (Hard Version)](dynamic-programming/masks-and-matrices/wise-men-hard-version/main.tz) | [1326/F2](https://codeforces.com/problemset/problem/1326/F2) | 3200 | bitmasks, dp, math | 5 |
| [Zero-XOR Array](dynamic-programming/masks-and-matrices/zero-xor-array/main.tz) | [1431/J](https://codeforces.com/problemset/problem/1431/J) | 3400 | *special, dp | 131 |
| [Making Shapes](dynamic-programming/masks-and-matrices/making-shapes/main.tz) | [1290/F](https://codeforces.com/problemset/problem/1290/F) | 3500 | dp | 42 |
| [Mark and Spaceship](dynamic-programming/masks-and-matrices/mark-and-spaceship/main.tz) | [1854/F](https://codeforces.com/problemset/problem/1854/F) | 3500 | brute force, dp | 18 |

### Number theory: divisors and remainders

Folder `number-theory/divisors-and-remainders`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Complicated GCD](number-theory/divisors-and-remainders/complicated-gcd/main.tz) | [664/A](https://codeforces.com/problemset/problem/664/A) | 800 | math, number theory | 28 |
| [Taymyr is calling you](number-theory/divisors-and-remainders/taymyr-is-calling-you/main.tz) | [764/A](https://codeforces.com/problemset/problem/764/A) | 800 | brute force, implementation, math | 32 |
| [I'm bored with life](number-theory/divisors-and-remainders/im-bored-with-life/main.tz) | [822/A](https://codeforces.com/problemset/problem/822/A) | 800 | implementation, math, number theory | 59 |
| [Lucky Division](number-theory/divisors-and-remainders/lucky-division/main.tz) | [122/A](https://codeforces.com/problemset/problem/122/A) | 1000 | brute force, number theory | 36 |
| [Fox and Number Game](number-theory/divisors-and-remainders/fox-and-number-game/main.tz) | [389/A](https://codeforces.com/problemset/problem/389/A) | 1000 | greedy, math | 34 |
| [Multiplication Table](number-theory/divisors-and-remainders/multiplication-table-577-a/main.tz) | [577/A](https://codeforces.com/problemset/problem/577/A) | 1000 | implementation, number theory | 47 |
| [Arpa’s hard exam and Mehrdad’s naive cheat](number-theory/divisors-and-remainders/arpas-hard-exam-and-mehrdads-naive-cheat/main.tz) | [742/A](https://codeforces.com/problemset/problem/742/A) | 1000 | implementation, math, number theory | 30 |
| [Irrational problem](number-theory/divisors-and-remainders/irrational-problem/main.tz) | [68/A](https://codeforces.com/problemset/problem/68/A) | 1100 | implementation, number theory | 41 |
| [Ebony and Ivory](number-theory/divisors-and-remainders/ebony-and-ivory/main.tz) | [633/A](https://codeforces.com/problemset/problem/633/A) | 1100 | brute force, math, number theory | 134 |
| [Alyona and Numbers](number-theory/divisors-and-remainders/alyona-and-numbers/main.tz) | [682/A](https://codeforces.com/problemset/problem/682/A) | 1100 | constructive algorithms, math, number theory | 128 |
| [Blown Garland](number-theory/divisors-and-remainders/blown-garland/main.tz) | [758/B](https://codeforces.com/problemset/problem/758/B) | 1100 | brute force, implementation, number theory | 65 |
| [k-rounding](number-theory/divisors-and-remainders/k-rounding/main.tz) | [858/A](https://codeforces.com/problemset/problem/858/A) | 1100 | brute force, math, number theory | 96 |
| [Perfect Number](number-theory/divisors-and-remainders/perfect-number/main.tz) | [919/B](https://codeforces.com/problemset/problem/919/B) | 1100 | binary search, brute force, dp, implementation, number theory | 35 |
| [Weird Subtraction Process](number-theory/divisors-and-remainders/weird-subtraction-process/main.tz) | [946/B](https://codeforces.com/problemset/problem/946/B) | 1100 | math, number theory | 81 |
| [Fortune Telling](number-theory/divisors-and-remainders/fortune-telling/main.tz) | [59/B](https://codeforces.com/problemset/problem/59/B) | 1200 | implementation, number theory | 43 |
| [Pseudorandom Sequence Period](number-theory/divisors-and-remainders/pseudorandom-sequence-period/main.tz) | [172/B](https://codeforces.com/problemset/problem/172/B) | 1200 | *special, implementation, number theory | 56 |
| [Two Bags of Potatoes](number-theory/divisors-and-remainders/two-bags-of-potatoes/main.tz) | [239/A](https://codeforces.com/problemset/problem/239/A) | 1200 | greedy, implementation, math | 40 |
| [The Wall](number-theory/divisors-and-remainders/the-wall/main.tz) | [340/A](https://codeforces.com/problemset/problem/340/A) | 1200 | math | 35 |
| [The Monster](number-theory/divisors-and-remainders/the-monster/main.tz) | [787/A](https://codeforces.com/problemset/problem/787/A) | 1200 | brute force, math, number theory | 58 |
| [Treasure Hunt](number-theory/divisors-and-remainders/treasure-hunt/main.tz) | [817/A](https://codeforces.com/problemset/problem/817/A) | 1200 | implementation, math, number theory | 61 |
| [LCM](number-theory/divisors-and-remainders/lcm/main.tz) | [1068/B](https://codeforces.com/problemset/problem/1068/B) | 1200 | math, number theory | 52 |
| [Nirvana](number-theory/divisors-and-remainders/nirvana/main.tz) | [1143/B](https://codeforces.com/problemset/problem/1143/B) | 1200 | brute force, math, number theory | 47 |
| [Heidi Learns Hashing (Easy)](number-theory/divisors-and-remainders/heidi-learns-hashing-easy/main.tz) | [1184/A1](https://codeforces.com/problemset/problem/1184/A1) | 1200 | brute force, math, number theory | 49 |
| [Easy Number Challenge](number-theory/divisors-and-remainders/easy-number-challenge/main.tz) | [236/B](https://codeforces.com/problemset/problem/236/B) | 1300 | implementation, number theory | 102 |
| [A Trivial Problem](number-theory/divisors-and-remainders/a-trivial-problem/main.tz) | [633/B](https://codeforces.com/problemset/problem/633/B) | 1300 | brute force, constructive algorithms, math, number theory | 68 |
| [Position in Fraction](number-theory/divisors-and-remainders/position-in-fraction/main.tz) | [900/B](https://codeforces.com/problemset/problem/900/B) | 1300 | math, number theory | 33 |
| [New Year's Eve](number-theory/divisors-and-remainders/new-years-eve/main.tz) | [912/B](https://codeforces.com/problemset/problem/912/B) | 1300 | bitmasks, constructive algorithms, number theory | 58 |
| [Chilly Willy](number-theory/divisors-and-remainders/chilly-willy/main.tz) | [248/B](https://codeforces.com/problemset/problem/248/B) | 1400 | math, number theory | 41 |
| [Routine Problem](number-theory/divisors-and-remainders/routine-problem/main.tz) | [337/B](https://codeforces.com/problemset/problem/337/B) | 1400 | greedy, math, number theory | 34 |
| [k-th divisor](number-theory/divisors-and-remainders/k-th-divisor/main.tz) | [762/A](https://codeforces.com/problemset/problem/762/A) | 1400 | math, number theory | 96 |
| [New Year and the Sphere Transmission](number-theory/divisors-and-remainders/new-year-and-the-sphere-transmission/main.tz) | [1091/C](https://codeforces.com/problemset/problem/1091/C) | 1400 | math, number theory | 22 |
| [Everyone is a Winner!](number-theory/divisors-and-remainders/everyone-is-a-winner/main.tz) | [1263/C](https://codeforces.com/problemset/problem/1263/C) | 1400 | binary search, math, meet-in-the-middle, number theory | 16 |
| [Little Dima and Equation](number-theory/divisors-and-remainders/little-dima-and-equation/main.tz) | [460/B](https://codeforces.com/problemset/problem/460/B) | 1500 | brute force, implementation, math, number theory | 48 |
| [LCM Challenge](number-theory/divisors-and-remainders/lcm-challenge/main.tz) | [235/A](https://codeforces.com/problemset/problem/235/A) | 1600 | number theory | 87 |
| [Quiz](number-theory/divisors-and-remainders/quiz/main.tz) | [337/C](https://codeforces.com/problemset/problem/337/C) | 1600 | binary search, greedy, math, matrices, number theory | 73 |
| [Rational Resistance](number-theory/divisors-and-remainders/rational-resistance/main.tz) | [343/A](https://codeforces.com/problemset/problem/343/A) | 1600 | math, number theory | 53 |
| [Modular Equations](number-theory/divisors-and-remainders/modular-equations/main.tz) | [495/B](https://codeforces.com/problemset/problem/495/B) | 1600 | math, number theory | 37 |
| [Divisibility](number-theory/divisors-and-remainders/divisibility/main.tz) | [597/A](https://codeforces.com/problemset/problem/597/A) | 1600 | math | 81 |
| [Block Towers](number-theory/divisors-and-remainders/block-towers/main.tz) | [626/C](https://codeforces.com/problemset/problem/626/C) | 1600 | brute force, greedy, math, number theory | 78 |
| [Joty and Chocolate](number-theory/divisors-and-remainders/joty-and-chocolate/main.tz) | [678/C](https://codeforces.com/problemset/problem/678/C) | 1600 | implementation, math, number theory | 185 |
| [Cave Painting](number-theory/divisors-and-remainders/cave-painting/main.tz) | [922/C](https://codeforces.com/problemset/problem/922/C) | 1600 | brute force, number theory | 90 |
| [Nastya Studies Informatics](number-theory/divisors-and-remainders/nastya-studies-informatics/main.tz) | [992/B](https://codeforces.com/problemset/problem/992/B) | 1600 | math, number theory | 108 |
| [Divide Candies](number-theory/divisors-and-remainders/divide-candies/main.tz) | [1056/B](https://codeforces.com/problemset/problem/1056/B) | 1600 | math, number theory | 20 |
| [Product 1 Modulo N](number-theory/divisors-and-remainders/product-1-modulo-n/main.tz) | [1514/C](https://codeforces.com/problemset/problem/1514/C) | 1600 | greedy, number theory | 8 |
| [Iterated Linear Function](number-theory/divisors-and-remainders/iterated-linear-function/main.tz) | [678/D](https://codeforces.com/problemset/problem/678/D) | 1700 | math, number theory | 36 |
| [Monitor](number-theory/divisors-and-remainders/monitor/main.tz) | [16/C](https://codeforces.com/problemset/problem/16/C) | 1800 | binary search, number theory | 39 |
| [Very Interesting Game](number-theory/divisors-and-remainders/very-interesting-game/main.tz) | [117/B](https://codeforces.com/problemset/problem/117/B) | 1800 | brute force, number theory | 94 |
| [Moodular Arithmetic](number-theory/divisors-and-remainders/moodular-arithmetic/main.tz) | [603/B](https://codeforces.com/problemset/problem/603/B) | 1800 | combinatorics, dfs and similar, dsu, math, number theory | 54 |
| [Fun with Integers](number-theory/divisors-and-remainders/fun-with-integers/main.tz) | [1062/D](https://codeforces.com/problemset/problem/1062/D) | 1800 | dfs and similar, graphs, implementation, math | 40 |
| [Neko does Maths](number-theory/divisors-and-remainders/neko-does-maths/main.tz) | [1152/C](https://codeforces.com/problemset/problem/1152/C) | 1800 | brute force, math, number theory | 108 |
| [Chocolate](number-theory/divisors-and-remainders/chocolate-490-d/main.tz) | [490/D](https://codeforces.com/problemset/problem/490/D) | 1900 | brute force, dfs and similar, math, meet-in-the-middle, number theory | 106 |
| [Vanya and Scales](number-theory/divisors-and-remainders/vanya-and-scales/main.tz) | [552/C](https://codeforces.com/problemset/problem/552/C) | 1900 | brute force, dp, greedy, math, meet-in-the-middle, number theory | 122 |
| [Maximal GCD](number-theory/divisors-and-remainders/maximal-gcd/main.tz) | [803/C](https://codeforces.com/problemset/problem/803/C) | 1900 | constructive algorithms, greedy, math | 131 |
| [Lucky Days](number-theory/divisors-and-remainders/lucky-days/main.tz) | [1055/C](https://codeforces.com/problemset/problem/1055/C) | 1900 | math, number theory | 30 |
| [Digital Root](number-theory/divisors-and-remainders/digital-root/main.tz) | [10/C](https://codeforces.com/problemset/problem/10/C) | 2000 | number theory | 40 |
| [Number Transformation](number-theory/divisors-and-remainders/number-transformation/main.tz) | [251/C](https://codeforces.com/problemset/problem/251/C) | 2000 | dp, greedy, number theory | 62 |
| [Multicolored Markers](number-theory/divisors-and-remainders/multicolored-markers/main.tz) | [1029/F](https://codeforces.com/problemset/problem/1029/F) | 2000 | binary search, brute force, math, number theory | 48 |
| [Chessboard Billiard](number-theory/divisors-and-remainders/chessboard-billiard/main.tz) | [74/C](https://codeforces.com/problemset/problem/74/C) | 2100 | dfs and similar, dsu, graphs, number theory | 64 |
| [Unsolvable](number-theory/divisors-and-remainders/unsolvable/main.tz) | [225/E](https://codeforces.com/problemset/problem/225/E) | 2100 | math, number theory | 40 |
| [Congruence Equation](number-theory/divisors-and-remainders/congruence-equation/main.tz) | [919/E](https://codeforces.com/problemset/problem/919/E) | 2100 | chinese remainder theorem, math, number theory | 60 |
| [Sum of Remainders](number-theory/divisors-and-remainders/sum-of-remainders/main.tz) | [616/E](https://codeforces.com/problemset/problem/616/E) | 2200 | implementation, math, number theory | 23 |
| [Kate and imperfection](number-theory/divisors-and-remainders/kate-and-imperfection/main.tz) | [1333/F](https://codeforces.com/problemset/problem/1333/F) | 2200 | greedy, implementation, math, number theory, sortings, two pointers | 25 |
| [Product Oriented Recurrence](number-theory/divisors-and-remainders/product-oriented-recurrence/main.tz) | [1182/E](https://codeforces.com/problemset/problem/1182/E) | 2300 | dp, math, matrices, number theory | 45 |
| [Cube Problem](number-theory/divisors-and-remainders/cube-problem/main.tz) | [293/C](https://codeforces.com/problemset/problem/293/C) | 2400 | brute force, math, number theory | 64 |
| [Alice, Bob, Oranges and Apples](number-theory/divisors-and-remainders/alice-bob-oranges-and-apples/main.tz) | [585/C](https://codeforces.com/problemset/problem/585/C) | 2400 | number theory | 54 |
| [Geometrical Progression](number-theory/divisors-and-remainders/geometrical-progression/main.tz) | [758/F](https://codeforces.com/problemset/problem/758/F) | 2400 | brute force, math, number theory | 109 |
| [Shaass and Painter Robot](number-theory/divisors-and-remainders/shaass-and-painter-robot/main.tz) | [294/D](https://codeforces.com/problemset/problem/294/D) | 2500 | brute force, implementation, number theory | 68 |
| [Two Arithmetic Progressions](number-theory/divisors-and-remainders/two-arithmetic-progressions/main.tz) | [710/D](https://codeforces.com/problemset/problem/710/D) | 2500 | math, number theory | 137 |
| [Polygons](number-theory/divisors-and-remainders/polygons/main.tz) | [1208/G](https://codeforces.com/problemset/problem/1208/G) | 2800 | greedy, math, number theory | 48 |
| [Long Binary String](number-theory/divisors-and-remainders/long-binary-string/main.tz) | [1698/G](https://codeforces.com/problemset/problem/1698/G) | 2900 | bitmasks, math, matrices, meet-in-the-middle, number theory | 24 |
| [Strange Triples](number-theory/divisors-and-remainders/strange-triples/main.tz) | [1796/F](https://codeforces.com/problemset/problem/1796/F) | 2900 | brute force, math, number theory | 40 |

### Number theory: primes

Folder `number-theory/primes`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Bachgold Problem](number-theory/primes/bachgold-problem/main.tz) | [749/A](https://codeforces.com/problemset/problem/749/A) | 800 | greedy, implementation, math, number theory | 29 |
| [Almost Prime](number-theory/primes/almost-prime/main.tz) | [26/A](https://codeforces.com/problemset/problem/26/A) | 900 | number theory | 23 |
| [Noldbach problem](number-theory/primes/noldbach-problem/main.tz) | [17/A](https://codeforces.com/problemset/problem/17/A) | 1000 | brute force, math, number theory | 35 |
| [Rectangular Game](number-theory/primes/rectangular-game/main.tz) | [177/B1](https://codeforces.com/problemset/problem/177/B1) | 1000 | number theory | 26 |
| [Square Difference](number-theory/primes/square-difference/main.tz) | [1033/B](https://codeforces.com/problemset/problem/1033/B) | 1100 | math, number theory | 59 |
| [Sherlock and his girlfriend](number-theory/primes/sherlock-and-his-girlfriend/main.tz) | [776/B](https://codeforces.com/problemset/problem/776/B) | 1200 | constructive algorithms, number theory | 27 |
| [Fox Dividing Cheese](number-theory/primes/fox-dividing-cheese/main.tz) | [371/B](https://codeforces.com/problemset/problem/371/B) | 1300 | math, number theory | 54 |
| [Duff in Love](number-theory/primes/duff-in-love/main.tz) | [588/B](https://codeforces.com/problemset/problem/588/B) | 1300 | math | 53 |
| [Cows and Primitive Roots](number-theory/primes/cows-and-primitive-roots/main.tz) | [284/A](https://codeforces.com/problemset/problem/284/A) | 1400 | implementation, math, number theory | 36 |
| [Vile Grasshoppers](number-theory/primes/vile-grasshoppers/main.tz) | [937/B](https://codeforces.com/problemset/problem/937/B) | 1400 | brute force, math, number theory | 58 |
| [Math](number-theory/primes/math/main.tz) | [1062/B](https://codeforces.com/problemset/problem/1062/B) | 1500 | greedy, math, number theory | 58 |
| [Tile Painting](number-theory/primes/tile-painting/main.tz) | [1242/A](https://codeforces.com/problemset/problem/1242/A) | 1500 | constructive algorithms, math, number theory | 62 |
| [ucyhf](number-theory/primes/ucyhf/main.tz) | [171/F](https://codeforces.com/problemset/problem/171/F) | 1600 | *special, brute force, implementation, number theory | 40 |
| [Primes on Interval](number-theory/primes/primes-on-interval/main.tz) | [237/C](https://codeforces.com/problemset/problem/237/C) | 1600 | binary search, number theory, two pointers | 55 |
| [Primes or Palindromes?](number-theory/primes/primes-or-palindromes/main.tz) | [568/A](https://codeforces.com/problemset/problem/568/A) | 1600 | brute force, implementation, math, number theory | 27 |
| [Taxes](number-theory/primes/taxes/program.tz) | [735/D](https://codeforces.com/problemset/problem/735/D) | 1600 | number theory | 85 |
| [Primal Sport](number-theory/primes/primal-sport/main.tz) | [923/A](https://codeforces.com/problemset/problem/923/A) | 1700 | math, number theory | 50 |
| [Trailing Loves (or L'oeufs?)](number-theory/primes/trailing-loves-or-loeufs/main.tz) | [1114/C](https://codeforces.com/problemset/problem/1114/C) | 1700 | brute force, implementation, math, number theory | 75 |
| [Primes and Multiplication](number-theory/primes/primes-and-multiplication/main.tz) | [1228/C](https://codeforces.com/problemset/problem/1228/C) | 1700 | math, number theory | 50 |
| [My pretty girl Noora](number-theory/primes/my-pretty-girl-noora/main.tz) | [822/D](https://codeforces.com/problemset/problem/822/D) | 1800 | brute force, dp, greedy, math, number theory | 66 |
| [Number With The Given Amount Of Divisors](number-theory/primes/number-with-the-given-amount-of-divisors/main.tz) | [27/E](https://codeforces.com/problemset/problem/27/E) | 2000 | brute force, dp, number theory | 22 |
| [ICPC Square](number-theory/primes/icpc-square/main.tz) | [2045/B](https://codeforces.com/problemset/problem/2045/B) | 2000 | math, number theory | 69 |
| [The Holmes Children](number-theory/primes/the-holmes-children/main.tz) | [776/E](https://codeforces.com/problemset/problem/776/E) | 2100 | math, number theory | 103 |
| [Double Happiness](number-theory/primes/double-happiness/main.tz) | [113/C](https://codeforces.com/problemset/problem/113/C) | 2200 | brute force, math, number theory | 61 |
| [Power Board](number-theory/primes/power-board/main.tz) | [1646/E](https://codeforces.com/problemset/problem/1646/E) | 2200 | brute force, dp, math, number theory | 144 |
| [Madoka and The Best University](number-theory/primes/madoka-and-the-best-university/main.tz) | [1717/E](https://codeforces.com/problemset/problem/1717/E) | 2200 | math, number theory | 17 |
| [Divisibility Rules](number-theory/primes/divisibility-rules/main.tz) | [180/B](https://codeforces.com/problemset/problem/180/B) | 2300 | math, number theory | 106 |
| [Coprime Arrays](number-theory/primes/coprime-arrays/main.tz) | [915/G](https://codeforces.com/problemset/problem/915/G) | 2300 | math, number theory | 55 |
| [Numbers](number-theory/primes/numbers/main.tz) | [83/D](https://codeforces.com/problemset/problem/83/D) | 2400 | dp, math, number theory | 117 |
| [The Neutral Zone](number-theory/primes/the-neutral-zone/main.tz) | [1017/F](https://codeforces.com/problemset/problem/1017/F) | 2500 | brute force, math | 18 |
| [Rotatable Number](number-theory/primes/rotatable-number/main.tz) | [303/D](https://codeforces.com/problemset/problem/303/D) | 2600 | math, number theory | 57 |
| [Superhero's Job](number-theory/primes/superheros-job/main.tz) | [541/D](https://codeforces.com/problemset/problem/541/D) | 2600 | - | 84 |
| [X-mouse in the Campus](number-theory/primes/x-mouse-in-the-campus/main.tz) | [1027/G](https://codeforces.com/problemset/problem/1027/G) | 2600 | bitmasks, math, number theory | 143 |

### Graphs: graphs

Folder `graphs/graphs`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [King Escape](graphs/graphs/king-escape/main.tz) | [1033/A](https://codeforces.com/problemset/problem/1033/A) | 1000 | dfs and similar, graphs, implementation | 42 |
| [Friends](graphs/graphs/friends/main.tz) | [94/B](https://codeforces.com/problemset/problem/94/B) | 1300 | graphs, implementation, math | 85 |
| [Vasya and Isolated Vertices](graphs/graphs/vasya-and-isolated-vertices/main.tz) | [1065/B](https://codeforces.com/problemset/problem/1065/B) | 1300 | constructive algorithms, graphs | 23 |
| [Strongly Connected City](graphs/graphs/strongly-connected-city/main.tz) | [475/B](https://codeforces.com/problemset/problem/475/B) | 1400 | brute force, dfs and similar, graphs, implementation | 81 |
| [Two Buttons](graphs/graphs/two-buttons/main.tz) | [520/B](https://codeforces.com/problemset/problem/520/B) | 1400 | dfs and similar, graphs, greedy, implementation, math, shortest paths | 51 |
| [Searching for Graph](graphs/graphs/searching-for-graph/main.tz) | [402/C](https://codeforces.com/problemset/problem/402/C) | 1500 | brute force, constructive algorithms, graphs | 21 |
| [Arpa's loud Owf and Mehrdad's evil plan](graphs/graphs/arpas-loud-owf-and-mehrdads-evil-plan/main.tz) | [741/A](https://codeforces.com/problemset/problem/741/A) | 1600 | dfs and similar, math | 88 |
| [Anadi and Domino](graphs/graphs/anadi-and-domino/main.tz) | [1210/A](https://codeforces.com/problemset/problem/1210/A) | 1700 | brute force, graphs | 57 |
| [1-2-3](graphs/graphs/1-2-3/main.tz) | [863/C](https://codeforces.com/problemset/problem/863/C) | 1800 | graphs, implementation | 31 |
| [Mahmoud and Ehab and the xor-MST](graphs/graphs/mahmoud-and-ehab-and-the-xor-mst/main.tz) | [959/E](https://codeforces.com/problemset/problem/959/E) | 1900 | bitmasks, dp, graphs, implementation, math | 25 |
| [Tidying Up](graphs/graphs/tidying-up/main.tz) | [316/C1](https://codeforces.com/problemset/problem/316/C1) | 2200 | flows | 23 |
| [Three Pieces](graphs/graphs/three-pieces/main.tz) | [1065/D](https://codeforces.com/problemset/problem/1065/D) | 2200 | dfs and similar, dp, shortest paths | 98 |
| [Water Level](graphs/graphs/water-level/main.tz) | [1461/E](https://codeforces.com/problemset/problem/1461/E) | 2200 | brute force, graphs, greedy, implementation, math | 98 |
| [Star MST](graphs/graphs/star-mst/main.tz) | [1657/E](https://codeforces.com/problemset/problem/1657/E) | 2200 | combinatorics, dp, graph matchings, math | 90 |
| [Node Pairs](graphs/graphs/node-pairs/main.tz) | [1763/E](https://codeforces.com/problemset/problem/1763/E) | 2200 | dp, graphs, math, number theory | 65 |
| [Interesting Graph and Apples](graphs/graphs/interesting-graph-and-apples/main.tz) | [9/E](https://codeforces.com/problemset/problem/9/E) | 2300 | dfs and similar, dsu, graphs | 66 |
| [Evacuation](graphs/graphs/evacuation/main.tz) | [78/E](https://codeforces.com/problemset/problem/78/E) | 2300 | flows, graphs, shortest paths | 71 |
| [Anti-Palindromize](graphs/graphs/anti-palindromize/main.tz) | [884/F](https://codeforces.com/problemset/problem/884/F) | 2500 | flows, graphs, greedy | 122 |
| [Gang Up](graphs/graphs/gang-up/main.tz) | [1187/G](https://codeforces.com/problemset/problem/1187/G) | 2500 | flows, graphs | 56 |
| [Sports Betting](graphs/graphs/sports-betting/main.tz) | [1556/F](https://codeforces.com/problemset/problem/1556/F) | 2500 | bitmasks, combinatorics, dp, graphs, math, probabilities | 27 |
| [Beads](graphs/graphs/beads/main.tz) | [8/E](https://codeforces.com/problemset/problem/8/E) | 2600 | dp, graphs | 70 |
| [Circling Round Treasures](graphs/graphs/circling-round-treasures/main.tz) | [375/C](https://codeforces.com/problemset/problem/375/C) | 2600 | bitmasks, shortest paths | 142 |
| [An unavoidable detour for home](graphs/graphs/an-unavoidable-detour-for-home/main.tz) | [814/E](https://codeforces.com/problemset/problem/814/E) | 2600 | combinatorics, dp, graphs, shortest paths | 40 |
| [Singer House](graphs/graphs/singer-house/main.tz) | [823/E](https://codeforces.com/problemset/problem/823/E) | 2800 | combinatorics, dp, graphs | 59 |
| [Strongly Connected Tournament](graphs/graphs/strongly-connected-tournament/main.tz) | [913/F](https://codeforces.com/problemset/problem/913/F) | 2800 | dp, graphs, math, probabilities | 26 |
| [Shake It!](graphs/graphs/shake-it/main.tz) | [848/D](https://codeforces.com/problemset/problem/848/D) | 2900 | combinatorics, dp, flows, graphs | 50 |
| [Take Metro](graphs/graphs/take-metro/main.tz) | [1056/G](https://codeforces.com/problemset/problem/1056/G) | 2900 | brute force, data structures, graphs | 43 |
| [Graph Coloring (hard version)](graphs/graphs/graph-coloring-hard-version/main.tz) | [1792/F2](https://codeforces.com/problemset/problem/1792/F2) | 2900 | brute force, combinatorics, divide and conquer, dp, fft, graphs | 17 |
| [Palindromic Hamiltonian Path](graphs/graphs/palindromic-hamiltonian-path/main.tz) | [1569/F](https://codeforces.com/problemset/problem/1569/F) | 3000 | brute force, dfs and similar, dp, graphs, hashing | 122 |
| [Chests and Keys](graphs/graphs/chests-and-keys/main.tz) | [1519/F](https://codeforces.com/problemset/problem/1519/F) | 3200 | bitmasks, brute force, dfs and similar, dp, flows | 113 |
| [Finding satisfactory solutions](graphs/graphs/finding-satisfactory-solutions/main.tz) | [1466/H](https://codeforces.com/problemset/problem/1466/H) | 3300 | combinatorics, dp, graphs, greedy, math | 74 |

### Graphs: trees and search

Folder `graphs/trees-and-search`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [The Way to Home](graphs/trees-and-search/the-way-to-home/main.tz) | [910/A](https://codeforces.com/problemset/problem/910/A) | 800 | dfs and similar, dp, greedy, implementation | 63 |
| [Transformation: from A to B](graphs/trees-and-search/transformation-from-a-to-b/main.tz) | [727/A](https://codeforces.com/problemset/problem/727/A) | 1000 | brute force, dfs and similar, math | 33 |
| [Statues](graphs/trees-and-search/statues/main.tz) | [128/A](https://codeforces.com/problemset/problem/128/A) | 1500 | dfs and similar | 46 |
| [Undoubtedly Lucky Numbers](graphs/trees-and-search/undoubtedly-lucky-numbers/main.tz) | [244/B](https://codeforces.com/problemset/problem/244/B) | 1600 | bitmasks, brute force, dfs and similar | 35 |
| [k-Tree](graphs/trees-and-search/k-tree/main.tz) | [431/C](https://codeforces.com/problemset/problem/431/C) | 1600 | dp, implementation, trees | 54 |
| [Guess Your Way Out!](graphs/trees-and-search/guess-your-way-out/main.tz) | [507/C](https://codeforces.com/problemset/problem/507/C) | 1700 | implementation, math, trees | 62 |
| [Required Length](graphs/trees-and-search/required-length/main.tz) | [1681/D](https://codeforces.com/problemset/problem/1681/D) | 1700 | brute force, dfs and similar, dp, hashing, shortest paths | 209 |
| [Pairs of Numbers](graphs/trees-and-search/pairs-of-numbers/main.tz) | [134/B](https://codeforces.com/problemset/problem/134/B) | 1900 | brute force, dfs and similar, math, number theory | 49 |
| [Solitaire](graphs/trees-and-search/solitaire/main.tz) | [208/B](https://codeforces.com/problemset/problem/208/B) | 1900 | dfs and similar, dp | 49 |
| [New Year and Fireworks](graphs/trees-and-search/new-year-and-fireworks/main.tz) | [750/D](https://codeforces.com/problemset/problem/750/D) | 1900 | brute force, data structures, dfs and similar, dp, implementation | 38 |
| [Reverse](graphs/trees-and-search/reverse/main.tz) | [1618/F](https://codeforces.com/problemset/problem/1618/F) | 2000 | bitmasks, constructive algorithms, dfs and similar, implementation, math, strings | 86 |
| [Greg and Friends](graphs/trees-and-search/greg-and-friends/program.tz) | [295/C](https://codeforces.com/problemset/problem/295/C) | 2100 | graphs | 44 |
| [Frog Jumping](graphs/trees-and-search/frog-jumping/main.tz) | [1146/D](https://codeforces.com/problemset/problem/1146/D) | 2100 | dfs and similar, math, number theory | 74 |
| [Neko and Aki's Prank](graphs/trees-and-search/neko-and-akis-prank/main.tz) | [1152/D](https://codeforces.com/problemset/problem/1152/D) | 2100 | dp, greedy, trees | 38 |
| [Divisor Tree](graphs/trees-and-search/divisor-tree/main.tz) | [337/E](https://codeforces.com/problemset/problem/337/E) | 2200 | brute force, number theory, trees | 41 |
| [Divisors](graphs/trees-and-search/divisors/main.tz) | [448/E](https://codeforces.com/problemset/problem/448/E) | 2200 | brute force, dfs and similar, implementation, number theory | 32 |
| [Guess the Tree](graphs/trees-and-search/guess-the-tree/program.tz) | [429/C](https://codeforces.com/problemset/problem/429/C) | 2300 | trees | 25 |
| [Knapsack](graphs/trees-and-search/knapsack/main.tz) | [1132/E](https://codeforces.com/problemset/problem/1132/E) | 2300 | dfs and similar, dp, greedy | 91 |
| [Sasha and Interesting Fact from Graph Theory](graphs/trees-and-search/sasha-and-interesting-fact-from-graph-theory/main.tz) | [1109/D](https://codeforces.com/problemset/problem/1109/D) | 2400 | brute force, combinatorics, dp, math, trees | 30 |
| [Balanced Binary Search Trees](graphs/trees-and-search/balanced-binary-search-trees/main.tz) | [1237/E](https://codeforces.com/problemset/problem/1237/E) | 2400 | dp, math | 84 |
| [Divisors and Table](graphs/trees-and-search/divisors-and-table/main.tz) | [1792/E](https://codeforces.com/problemset/problem/1792/E) | 2400 | brute force, dfs and similar, dp, number theory | 62 |
| [Genetic engineering](graphs/trees-and-search/genetic-engineering/main.tz) | [86/C](https://codeforces.com/problemset/problem/86/C) | 2500 | dp, string suffix structures, trees | 95 |
| [Multiset of Strings](graphs/trees-and-search/multiset-of-strings/main.tz) | [1709/F](https://codeforces.com/problemset/problem/1709/F) | 2500 | bitmasks, brute force, dp, fft, flows, graphs, math, meet-in-the-middle, trees | 33 |
| [Ksenia and Combinatorics](graphs/trees-and-search/ksenia-and-combinatorics/main.tz) | [382/E](https://codeforces.com/problemset/problem/382/E) | 2600 | combinatorics, dp | 66 |
| [Mathematics Curriculum](graphs/trees-and-search/mathematics-curriculum/main.tz) | [1580/B](https://codeforces.com/problemset/problem/1580/B) | 2600 | brute force, combinatorics, dp, trees | 46 |
| [Tree Sum](graphs/trees-and-search/tree-sum/main.tz) | [1762/E](https://codeforces.com/problemset/problem/1762/E) | 2600 | combinatorics, math, trees | 25 |
| [Uniformly Branched Trees](graphs/trees-and-search/uniformly-branched-trees/main.tz) | [724/F](https://codeforces.com/problemset/problem/724/F) | 2700 | combinatorics, dp, trees | 52 |
| [Bracket Insertion](graphs/trees-and-search/bracket-insertion/main.tz) | [1781/F](https://codeforces.com/problemset/problem/1781/F) | 2700 | combinatorics, dp, math, trees | 28 |
| [Mashtali and Hagh Trees](graphs/trees-and-search/mashtali-and-hagh-trees/main.tz) | [1528/E](https://codeforces.com/problemset/problem/1528/E) | 2900 | combinatorics, dp, trees | 21 |
| [Equal Trees](graphs/trees-and-search/equal-trees/main.tz) | [1958/I](https://codeforces.com/problemset/problem/1958/I) | 3100 | *special, graphs, meet-in-the-middle | 64 |
| [New Year and Binary Tree Paths](graphs/trees-and-search/new-year-and-binary-tree-paths/main.tz) | [750/G](https://codeforces.com/problemset/problem/750/G) | 3200 | bitmasks, brute force, combinatorics, dp | 44 |
| [Ember and Storm's Tree Game](graphs/trees-and-search/ember-and-storms-tree-game/main.tz) | [914/H](https://codeforces.com/problemset/problem/914/H) | 3400 | combinatorics, dp, games, trees | 108 |
| [Two Sorts](graphs/trees-and-search/two-sorts/main.tz) | [1601/F](https://codeforces.com/problemset/problem/1601/F) | 3400 | binary search, dfs and similar, math, meet-in-the-middle | 121 |

### Brute force

Folder `brute-force`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Ball Game](brute-force/ball-game/main.tz) | [46/A](https://codeforces.com/problemset/problem/46/A) | 800 | brute force, implementation | 33 |
| [Panoramix's Prediction](brute-force/panoramixs-prediction/main.tz) | [80/A](https://codeforces.com/problemset/problem/80/A) | 800 | brute force | 45 |
| [Insomnia cure](brute-force/insomnia-cure/main.tz) | [148/A](https://codeforces.com/problemset/problem/148/A) | 800 | constructive algorithms, implementation, math | 40 |
| [System of Equations](brute-force/system-of-equations/main.tz) | [214/A](https://codeforces.com/problemset/problem/214/A) | 800 | brute force | 54 |
| [Games](brute-force/games/main.tz) | [268/A](https://codeforces.com/problemset/problem/268/A) | 800 | brute force | 31 |
| [Beautiful Year](brute-force/beautiful-year/main.tz) | [271/A](https://codeforces.com/problemset/problem/271/A) | 800 | brute force | 27 |
| [Cakeminator](brute-force/cakeminator/main.tz) | [330/A](https://codeforces.com/problemset/problem/330/A) | 800 | brute force, implementation | 42 |
| [Playing with Dice](brute-force/playing-with-dice/main.tz) | [378/A](https://codeforces.com/problemset/problem/378/A) | 800 | brute force | 38 |
| [Buy a Shovel](brute-force/buy-a-shovel/main.tz) | [732/A](https://codeforces.com/problemset/problem/732/A) | 800 | brute force, constructive algorithms, implementation, math | 54 |
| [Buying A House](brute-force/buying-a-house/main.tz) | [796/A](https://codeforces.com/problemset/problem/796/A) | 800 | brute force, implementation | 58 |
| [Vladik and Courtesy](brute-force/vladik-and-courtesy/main.tz) | [811/A](https://codeforces.com/problemset/problem/811/A) | 800 | brute force, implementation | 42 |
| [Fraction](brute-force/fraction/main.tz) | [854/A](https://codeforces.com/problemset/problem/854/A) | 800 | brute force, constructive algorithms, math | 26 |
| [New Year and Counting Cards](brute-force/new-year-and-counting-cards/main.tz) | [908/A](https://codeforces.com/problemset/problem/908/A) | 800 | brute force, implementation | 38 |
| [Eleven](brute-force/eleven/main.tz) | [918/A](https://codeforces.com/problemset/problem/918/A) | 800 | brute force, implementation | 18 |
| [Fafa and his Company](brute-force/fafa-and-his-company/main.tz) | [935/A](https://codeforces.com/problemset/problem/935/A) | 800 | brute force, implementation | 33 |
| [Mishka and Contest](brute-force/mishka-and-contest/main.tz) | [999/A](https://codeforces.com/problemset/problem/999/A) | 800 | brute force, implementation | 48 |
| [Phone Numbers](brute-force/phone-numbers/main.tz) | [1060/A](https://codeforces.com/problemset/problem/1060/A) | 800 | brute force | 99 |
| [Gennady and a Card Game](brute-force/gennady-and-a-card-game/main.tz) | [1097/A](https://codeforces.com/problemset/problem/1097/A) | 800 | brute force, implementation | 28 |
| [Tokitsukaze and Enhancement](brute-force/tokitsukaze-and-enhancement/main.tz) | [1191/A](https://codeforces.com/problemset/problem/1191/A) | 800 | brute force | 21 |
| [Distinct Digits](brute-force/distinct-digits/main.tz) | [1228/A](https://codeforces.com/problemset/problem/1228/A) | 800 | brute force, implementation | 19 |
| [Dawid and Bags of Candies](brute-force/dawid-and-bags-of-candies/main.tz) | [1230/A](https://codeforces.com/problemset/problem/1230/A) | 800 | brute force, implementation | 70 |
| [Generous Kefa](brute-force/generous-kefa/main.tz) | [841/A](https://codeforces.com/problemset/problem/841/A) | 900 | brute force, implementation | 114 |
| [Quasi-palindrome](brute-force/quasi-palindrome/main.tz) | [863/A](https://codeforces.com/problemset/problem/863/A) | 900 | brute force, implementation | 44 |
| [Search for Pretty Integers](brute-force/search-for-pretty-integers/main.tz) | [870/A](https://codeforces.com/problemset/problem/870/A) | 900 | brute force, implementation | 52 |
| [Lucky Sum of Digits](brute-force/lucky-sum-of-digits/main.tz) | [109/A](https://codeforces.com/problemset/problem/109/A) | 1000 | brute force, implementation | 39 |
| [Lucky Substring](brute-force/lucky-substring/main.tz) | [122/B](https://codeforces.com/problemset/problem/122/B) | 1000 | brute force, implementation | 42 |
| [Tavas and Nafas](brute-force/tavas-and-nafas/main.tz) | [535/A](https://codeforces.com/problemset/problem/535/A) | 1000 | brute force, implementation | 100 |
| [Raising Bacteria](brute-force/raising-bacteria/main.tz) | [579/A](https://codeforces.com/problemset/problem/579/A) | 1000 | bitmasks | 36 |
| [Robot Sequence](brute-force/robot-sequence/main.tz) | [626/A](https://codeforces.com/problemset/problem/626/A) | 1000 | brute force, implementation | 25 |
| [Karen and Morning](brute-force/karen-and-morning/main.tz) | [816/A](https://codeforces.com/problemset/problem/816/A) | 1000 | brute force, implementation | 160 |
| [ACM ICPC](brute-force/acm-icpc/main.tz) | [886/A](https://codeforces.com/problemset/problem/886/A) | 1000 | brute force | 53 |
| [Beautiful Divisors](brute-force/beautiful-divisors/main.tz) | [893/B](https://codeforces.com/problemset/problem/893/B) | 1000 | brute force, implementation | 49 |
| [The Fair Nut and Elevator](brute-force/the-fair-nut-and-elevator/main.tz) | [1084/A](https://codeforces.com/problemset/problem/1084/A) | 1000 | brute force, implementation | 33 |
| [Easy As ABC](brute-force/easy-as-abc/main.tz) | [1906/A](https://codeforces.com/problemset/problem/1906/A) | 1000 | brute force | 55 |
| [Heads or Tails](brute-force/heads-or-tails/main.tz) | [242/A](https://codeforces.com/problemset/problem/242/A) | 1100 | brute force, implementation | 18 |
| [Little Elephant and Magic Square](brute-force/little-elephant-and-magic-square/main.tz) | [259/B](https://codeforces.com/problemset/problem/259/B) | 1100 | brute force, implementation | 24 |
| [IQ Test](brute-force/iq-test-287-a/main.tz) | [287/A](https://codeforces.com/problemset/problem/287/A) | 1100 | brute force, implementation | 30 |
| [Kitahara Haruki's Gift](brute-force/kitahara-harukis-gift/main.tz) | [433/A](https://codeforces.com/problemset/problem/433/A) | 1100 | brute force, implementation | 50 |
| [Giga Tower](brute-force/giga-tower/main.tz) | [488/A](https://codeforces.com/problemset/problem/488/A) | 1100 | brute force | 35 |
| [Two Bases](brute-force/two-bases/main.tz) | [602/A](https://codeforces.com/problemset/problem/602/A) | 1100 | brute force, implementation | 118 |
| [Orchestra](brute-force/orchestra/main.tz) | [635/A](https://codeforces.com/problemset/problem/635/A) | 1100 | brute force, implementation | 22 |
| [Ilya and tic-tac-toe game](brute-force/ilya-and-tic-tac-toe-game/main.tz) | [754/B](https://codeforces.com/problemset/problem/754/B) | 1100 | brute force, implementation | 95 |
| [Carrot Cakes](brute-force/carrot-cakes/main.tz) | [799/A](https://codeforces.com/problemset/problem/799/A) | 1100 | brute force, implementation | 93 |
| [Vicious Keyboard](brute-force/vicious-keyboard/main.tz) | [801/A](https://codeforces.com/problemset/problem/801/A) | 1100 | brute force | 63 |
| [Mancala](brute-force/mancala/main.tz) | [975/B](https://codeforces.com/problemset/problem/975/B) | 1100 | brute force, implementation | 26 |
| [Chord](brute-force/chord/main.tz) | [88/A](https://codeforces.com/problemset/problem/88/A) | 1200 | brute force, implementation | 75 |
| [Two Problems](brute-force/two-problems/main.tz) | [203/A](https://codeforces.com/problemset/problem/203/A) | 1200 | brute force, implementation | 51 |
| [Shower Line](brute-force/shower-line/main.tz) | [431/B](https://codeforces.com/problemset/problem/431/B) | 1200 | brute force, implementation | 31 |
| [Tokitsukaze and Mahjong](brute-force/tokitsukaze-and-mahjong/main.tz) | [1191/B](https://codeforces.com/problemset/problem/1191/B) | 1200 | brute force, implementation | 213 |
| [IQ test](brute-force/iq-test/main.tz) | [25/A](https://codeforces.com/problemset/problem/25/A) | 1300 | brute force | 32 |
| [Lucky Mask](brute-force/lucky-mask/main.tz) | [146/B](https://codeforces.com/problemset/problem/146/B) | 1300 | brute force, implementation | 43 |
| [Calendar](brute-force/calendar/main.tz) | [304/B](https://codeforces.com/problemset/problem/304/B) | 1300 | brute force, implementation | 40 |
| [King of Thieves](brute-force/king-of-thieves/main.tz) | [526/A](https://codeforces.com/problemset/problem/526/A) | 1300 | brute force, implementation | 65 |
| [New Year and Old Property](brute-force/new-year-and-old-property/main.tz) | [611/B](https://codeforces.com/problemset/problem/611/B) | 1300 | bitmasks, brute force, implementation | 103 |
| [Economy Game](brute-force/economy-game/main.tz) | [681/B](https://codeforces.com/problemset/problem/681/B) | 1300 | brute force | 63 |
| [Alyona and copybooks](brute-force/alyona-and-copybooks/main.tz) | [740/A](https://codeforces.com/problemset/problem/740/A) | 1300 | brute force, implementation | 89 |
| [T-Shirt Hunt](brute-force/t-shirt-hunt/main.tz) | [807/B](https://codeforces.com/problemset/problem/807/B) | 1300 | brute force, implementation | 48 |
| [Cubes for Masha](brute-force/cubes-for-masha/main.tz) | [887/B](https://codeforces.com/problemset/problem/887/B) | 1300 | brute force, implementation | 96 |
| [Chtholly's request](brute-force/chthollys-request/main.tz) | [897/B](https://codeforces.com/problemset/problem/897/B) | 1300 | brute force | 26 |
| [Magic Forest](brute-force/magic-forest/main.tz) | [922/B](https://codeforces.com/problemset/problem/922/B) | 1300 | brute force | 44 |
| [Robot Bicorn Attack](brute-force/robot-bicorn-attack/main.tz) | [175/A](https://codeforces.com/problemset/problem/175/A) | 1400 | brute force, implementation | 134 |
| [Permutations](brute-force/permutations-513-b1/main.tz) | [513/B1](https://codeforces.com/problemset/problem/513/B1) | 1400 | brute force | 19 |
| [Cutting Banner](brute-force/cutting-banner/main.tz) | [537/A](https://codeforces.com/problemset/problem/537/A) | 1400 | brute force, implementation | 55 |
| [Preparing Olympiad](brute-force/preparing-olympiad/main.tz) | [550/B](https://codeforces.com/problemset/problem/550/B) | 1400 | bitmasks, brute force | 30 |
| [Link/Cut Tree](brute-force/link-cut-tree/main.tz) | [614/A](https://codeforces.com/problemset/problem/614/A) | 1500 | brute force, implementation | 44 |
| [Curriculum Vitae](brute-force/curriculum-vitae/main.tz) | [846/A](https://codeforces.com/problemset/problem/846/A) | 1500 | brute force, implementation | 18 |
| [Solution for Cube](brute-force/solution-for-cube/main.tz) | [887/C](https://codeforces.com/problemset/problem/887/C) | 1500 | brute force, implementation | 48 |
| [Equalizing by Division (easy version)](brute-force/equalizing-by-division-easy-version/main.tz) | [1213/D1](https://codeforces.com/problemset/problem/1213/D1) | 1500 | brute force, implementation | 29 |
| [Smallest number](brute-force/smallest-number/main.tz) | [55/B](https://codeforces.com/problemset/problem/55/B) | 1600 | brute force | 60 |
| [Perfect Pair](brute-force/perfect-pair/main.tz) | [317/A](https://codeforces.com/problemset/problem/317/A) | 1600 | brute force | 70 |
| [Five-In-a-Row](brute-force/five-in-a-row/main.tz) | [825/B](https://codeforces.com/problemset/problem/825/B) | 1600 | brute force, implementation | 156 |
| [Bulls and Cows](brute-force/bulls-and-cows/main.tz) | [63/C](https://codeforces.com/problemset/problem/63/C) | 1700 | brute force, implementation | 59 |
| [Help Victoria the Wise](brute-force/help-victoria-the-wise/main.tz) | [98/A](https://codeforces.com/problemset/problem/98/A) | 1700 | brute force, implementation | 48 |
| [Borya and Hanabi](brute-force/borya-and-hanabi/main.tz) | [442/A](https://codeforces.com/problemset/problem/442/A) | 1700 | bitmasks, brute force, implementation | 54 |
| [Football Championship](brute-force/football-championship/main.tz) | [200/C](https://codeforces.com/problemset/problem/200/C) | 1800 | brute force, implementation | 54 |
| [One-Based Arithmetic](brute-force/one-based-arithmetic/main.tz) | [1212/F](https://codeforces.com/problemset/problem/1212/F) | 1800 | *special, brute force | 61 |
| [Open Communication](brute-force/open-communication/main.tz) | [993/B](https://codeforces.com/problemset/problem/993/B) | 1900 | bitmasks, brute force | 52 |
| [Twisted Circuit](brute-force/twisted-circuit/main.tz) | [784/E](https://codeforces.com/problemset/problem/784/E) | 2000 | *special, brute force, implementation | 16 |
| [Crosses](brute-force/crosses/main.tz) | [215/C](https://codeforces.com/problemset/problem/215/C) | 2100 | brute force, implementation | 61 |
| [Synchrophasotron](brute-force/synchrophasotron/main.tz) | [68/C](https://codeforces.com/problemset/problem/68/C) | 2200 | brute force | 82 |
| [Lift and Throw](brute-force/lift-and-throw/main.tz) | [105/E](https://codeforces.com/problemset/problem/105/E) | 2500 | brute force | 82 |

### Strings

Folder `strings`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Borze](strings/borze/main.tz) | [32/B](https://codeforces.com/problemset/problem/32/B) | 800 | expression parsing, implementation | 30 |
| [Translation](strings/translation/main.tz) | [41/A](https://codeforces.com/problemset/problem/41/A) | 800 | implementation, strings | 46 |
| [Word](strings/word/main.tz) | [59/A](https://codeforces.com/problemset/problem/59/A) | 800 | implementation, strings | 30 |
| [Petya and Strings](strings/petya-and-strings/main.tz) | [112/A](https://codeforces.com/problemset/problem/112/A) | 800 | implementation, strings | 53 |
| [Amusing Joke](strings/amusing-joke/main.tz) | [141/A](https://codeforces.com/problemset/problem/141/A) | 800 | implementation, sortings, strings | 54 |
| [LLPS](strings/llps/main.tz) | [202/A](https://codeforces.com/problemset/problem/202/A) | 800 | binary search, bitmasks, brute force, greedy, implementation, strings | 54 |
| [Boy or Girl](strings/boy-or-girl/main.tz) | [236/A](https://codeforces.com/problemset/problem/236/A) | 800 | brute force, implementation, strings | 85 |
| [Queue at the School](strings/queue-at-the-school/main.tz) | [266/B](https://codeforces.com/problemset/problem/266/B) | 800 | constructive algorithms, graph matchings, implementation, shortest paths | 44 |
| [Helpful Maths](strings/helpful-maths/main.tz) | [339/A](https://codeforces.com/problemset/problem/339/A) | 800 | greedy, implementation, sortings, strings | 21 |
| [Pangram](strings/pangram/main.tz) | [520/A](https://codeforces.com/problemset/problem/520/A) | 800 | implementation, strings | 59 |
| [Night at the Museum](strings/night-at-the-museum/main.tz) | [731/A](https://codeforces.com/problemset/problem/731/A) | 800 | implementation, strings | 44 |
| [Ostap and Grasshopper](strings/ostap-and-grasshopper/main.tz) | [735/A](https://codeforces.com/problemset/problem/735/A) | 800 | implementation, strings | 83 |
| [Right-Left Cipher](strings/right-left-cipher/main.tz) | [1085/A](https://codeforces.com/problemset/problem/1085/A) | 800 | implementation, strings | 15 |
| [Love "A"](strings/love-a/main.tz) | [1146/A](https://codeforces.com/problemset/problem/1146/A) | 800 | implementation, strings | 19 |
| [Restoring Password](strings/restoring-password/main.tz) | [94/A](https://codeforces.com/problemset/problem/94/A) | 900 | implementation, strings | 50 |
| [Football](strings/football/main.tz) | [96/A](https://codeforces.com/problemset/problem/96/A) | 900 | implementation, strings | 44 |
| [Dubstep](strings/dubstep/main.tz) | [208/A](https://codeforces.com/problemset/problem/208/A) | 900 | strings | 71 |
| [Kyoya and Photobooks](strings/kyoya-and-photobooks/main.tz) | [554/A](https://codeforces.com/problemset/problem/554/A) | 900 | brute force, math, strings | 33 |
| [Interview with Oleg](strings/interview-with-oleg/main.tz) | [729/A](https://codeforces.com/problemset/problem/729/A) | 900 | implementation, strings | 48 |
| [Hongcow Learns the Cyclic Shift](strings/hongcow-learns-the-cyclic-shift/main.tz) | [745/A](https://codeforces.com/problemset/problem/745/A) | 900 | implementation, strings | 28 |
| [Bark to Unlock](strings/bark-to-unlock/main.tz) | [868/A](https://codeforces.com/problemset/problem/868/A) | 900 | brute force, implementation, strings | 90 |
| [Antipalindrome](strings/antipalindrome/main.tz) | [981/A](https://codeforces.com/problemset/problem/981/A) | 900 | brute force, implementation, strings | 133 |
| [A Blend of Springtime](strings/a-blend-of-springtime/main.tz) | [989/A](https://codeforces.com/problemset/problem/989/A) | 900 | implementation, strings | 37 |
| [Romaji](strings/romaji/main.tz) | [1008/A](https://codeforces.com/problemset/problem/1008/A) | 900 | implementation, strings | 57 |
| [Chat room](strings/chat-room/main.tz) | [58/A](https://codeforces.com/problemset/problem/58/A) | 1000 | greedy, strings | 40 |
| [Palindromic Times](strings/palindromic-times/main.tz) | [108/A](https://codeforces.com/problemset/problem/108/A) | 1000 | implementation, strings | 36 |
| [String Task](strings/string-task/program.tz) | [118/A](https://codeforces.com/problemset/problem/118/A) | 1000 | implementation | 42 |
| [cAPS lOCK](strings/caps-lock/main.tz) | [131/A](https://codeforces.com/problemset/problem/131/A) | 1000 | implementation, strings | 56 |
| [Little Elephant and Chess](strings/little-elephant-and-chess/main.tz) | [259/A](https://codeforces.com/problemset/problem/259/A) | 1000 | brute force, strings | 33 |
| [Eevee](strings/eevee/main.tz) | [452/A](https://codeforces.com/problemset/problem/452/A) | 1000 | brute force, implementation, strings | 20 |
| [Mike and palindrome](strings/mike-and-palindrome/main.tz) | [798/A](https://codeforces.com/problemset/problem/798/A) | 1000 | brute force, constructive algorithms, strings | 99 |
| [Polycarp and Letters](strings/polycarp-and-letters/main.tz) | [864/B](https://codeforces.com/problemset/problem/864/B) | 1000 | brute force, implementation, strings | 72 |
| [Maxim and Biology](strings/maxim-and-biology/main.tz) | [1151/A](https://codeforces.com/problemset/problem/1151/A) | 1000 | brute force, strings | 36 |
| [Letter](strings/letter/main.tz) | [43/B](https://codeforces.com/problemset/problem/43/B) | 1100 | implementation, strings | 30 |
| [Lucky String](strings/lucky-string/main.tz) | [110/B](https://codeforces.com/problemset/problem/110/B) | 1100 | constructive algorithms, strings | 27 |
| [Set of Strings](strings/set-of-strings/main.tz) | [544/A](https://codeforces.com/problemset/problem/544/A) | 1100 | implementation, strings | 33 |
| [Text Document Analysis](strings/text-document-analysis/main.tz) | [723/B](https://codeforces.com/problemset/problem/723/B) | 1100 | expression parsing, implementation, strings | 41 |
| [Code obfuscation](strings/code-obfuscation/main.tz) | [765/B](https://codeforces.com/problemset/problem/765/B) | 1100 | greedy, implementation, strings | 59 |
| [Alex and broken contest](strings/alex-and-broken-contest/main.tz) | [877/A](https://codeforces.com/problemset/problem/877/A) | 1100 | implementation, strings | 55 |
| [You're Given a String...](strings/youre-given-a-string/main.tz) | [23/A](https://codeforces.com/problemset/problem/23/A) | 1200 | brute force, greedy | 45 |
| [Page Numbers](strings/page-numbers/main.tz) | [34/C](https://codeforces.com/problemset/problem/34/C) | 1300 | expression parsing, implementation, sortings, strings | 26 |
| [Email address](strings/email-address/main.tz) | [41/C](https://codeforces.com/problemset/problem/41/C) | 1300 | expression parsing, implementation | 52 |
| [Petya and Java](strings/petya-and-java/main.tz) | [66/A](https://codeforces.com/problemset/problem/66/A) | 1300 | implementation, strings | 90 |
| [Polo the Penguin and Strings](strings/polo-the-penguin-and-strings/main.tz) | [288/A](https://codeforces.com/problemset/problem/288/A) | 1300 | greedy | 24 |
| [Bear and Compressing](strings/bear-and-compressing/program.tz) | [653/B](https://codeforces.com/problemset/problem/653/B) | 1300 | strings | 32 |
| [Many Equal Substrings](strings/many-equal-substrings/main.tz) | [1029/A](https://codeforces.com/problemset/problem/1029/A) | 1300 | implementation, strings | 78 |
| [Suffix Structures](strings/suffix-structures/main.tz) | [448/B](https://codeforces.com/problemset/problem/448/B) | 1400 | implementation, strings | 36 |
| [Barnicle](strings/barnicle/main.tz) | [697/B](https://codeforces.com/problemset/problem/697/B) | 1400 | brute force, implementation, math, strings | 42 |
| [String Typing](strings/string-typing/main.tz) | [954/B](https://codeforces.com/problemset/problem/954/B) | 1400 | implementation, strings | 148 |
| [Sysadmin Bob](strings/sysadmin-bob/main.tz) | [31/B](https://codeforces.com/problemset/problem/31/B) | 1500 | greedy, implementation, strings | 76 |
| [Kolya and Tandem Repeat](strings/kolya-and-tandem-repeat/main.tz) | [443/B](https://codeforces.com/problemset/problem/443/B) | 1500 | brute force, implementation, strings | 34 |
| [Title](strings/title/main.tz) | [59/C](https://codeforces.com/problemset/problem/59/C) | 1600 | expression parsing | 76 |
| [Remove Adjacent](strings/remove-adjacent/main.tz) | [1321/C](https://codeforces.com/problemset/problem/1321/C) | 1600 | brute force, constructive algorithms, greedy, strings | 47 |
| [Nephren gives a riddle](strings/nephren-gives-a-riddle/program.tz) | [896/A](https://codeforces.com/problemset/problem/896/A) | 1700 | binary search | 36 |
| [Jabber ID](strings/jabber-id/main.tz) | [21/A](https://codeforces.com/problemset/problem/21/A) | 1900 | implementation, strings | 98 |
| [Subsequences (hard version)](strings/subsequences-hard-version/main.tz) | [1183/H](https://codeforces.com/problemset/problem/1183/H) | 1900 | dp, strings | 70 |
| [Ability To Convert](strings/ability-to-convert/main.tz) | [758/D](https://codeforces.com/problemset/problem/758/D) | 2000 | constructive algorithms, dp, greedy, math, strings | 102 |
| [Subsequences (easy version)](strings/subsequences-easy-version/main.tz) | [1183/E](https://codeforces.com/problemset/problem/1183/E) | 2000 | dp, graphs, implementation, shortest paths | 59 |
| [Subsequences of Length Two](strings/subsequences-of-length-two/main.tz) | [1409/F](https://codeforces.com/problemset/problem/1409/F) | 2100 | dp, strings | 50 |
| [Fibonacci Suffix](strings/fibonacci-suffix/main.tz) | [1065/G](https://codeforces.com/problemset/problem/1065/G) | 2700 | strings | 186 |
| [Chainword](strings/chainword/main.tz) | [1511/F](https://codeforces.com/problemset/problem/1511/F) | 2700 | brute force, data structures, dp, matrices, string suffix structures, strings | 44 |
| [Majority](strings/majority/main.tz) | [1750/F](https://codeforces.com/problemset/problem/1750/F) | 2700 | combinatorics, dp, math, strings | 23 |
| [Serval and Brain Power](strings/serval-and-brain-power/main.tz) | [1789/F](https://codeforces.com/problemset/problem/1789/F) | 2700 | bitmasks, brute force, dp, greedy, implementation, strings | 279 |
| [Wrap Around](strings/wrap-around/main.tz) | [1038/F](https://codeforces.com/problemset/problem/1038/F) | 2900 | dp, strings | 131 |
| [Mr. Kitayuta's Gift](strings/mr-kitayutas-gift/main.tz) | [506/E](https://codeforces.com/problemset/problem/506/E) | 3000 | combinatorics, dp, matrices, strings | 134 |
| [Expected Value Again](strings/expected-value-again/main.tz) | [1205/E](https://codeforces.com/problemset/problem/1205/E) | 3100 | combinatorics, strings | 39 |
| [Permutation Concatenation](strings/permutation-concatenation/main.tz) | [1266/G](https://codeforces.com/problemset/problem/1266/G) | 3300 | string suffix structures | 18 |

### Games and constructive

Folder `games-and-constructive`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Game](games-and-constructive/game/main.tz) | [513/A](https://codeforces.com/problemset/problem/513/A) | 800 | constructive algorithms, math | 20 |
| [Nicholas and Permutation](games-and-constructive/nicholas-and-permutation/main.tz) | [676/A](https://codeforces.com/problemset/problem/676/A) | 800 | constructive algorithms, implementation | 159 |
| [Sasha and Sticks](games-and-constructive/sasha-and-sticks/main.tz) | [832/A](https://codeforces.com/problemset/problem/832/A) | 800 | games, math | 62 |
| [Mahmoud and Ehab and the even-odd game](games-and-constructive/mahmoud-and-ehab-and-the-even-odd-game/main.tz) | [959/A](https://codeforces.com/problemset/problem/959/A) | 800 | games, math | 20 |
| [Definite Game](games-and-constructive/definite-game/main.tz) | [1081/A](https://codeforces.com/problemset/problem/1081/A) | 800 | constructive algorithms, math | 54 |
| [Dasha and Stairs](games-and-constructive/dasha-and-stairs/main.tz) | [761/A](https://codeforces.com/problemset/problem/761/A) | 1000 | brute force, constructive algorithms, implementation, math | 21 |
| [Nastya Is Playing Computer Games](games-and-constructive/nastya-is-playing-computer-games/main.tz) | [1136/B](https://codeforces.com/problemset/problem/1136/B) | 1000 | constructive algorithms, math | 79 |
| [Collective Mindsets (easy)](games-and-constructive/collective-mindsets-easy/main.tz) | [690/A1](https://codeforces.com/problemset/problem/690/A1) | 1100 | - | 30 |
| [Little Frog](games-and-constructive/little-frog/main.tz) | [53/C](https://codeforces.com/problemset/problem/53/C) | 1200 | constructive algorithms | 10 |
| [Gerald is into Art](games-and-constructive/gerald-is-into-art/main.tz) | [560/B](https://codeforces.com/problemset/problem/560/B) | 1200 | constructive algorithms, implementation | 101 |
| [Amity Assessment](games-and-constructive/amity-assessment/main.tz) | [645/A](https://codeforces.com/problemset/problem/645/A) | 1200 | brute force, constructive algorithms, implementation | 102 |
| [Maxim Buys an Apartment](games-and-constructive/maxim-buys-an-apartment/main.tz) | [854/B](https://codeforces.com/problemset/problem/854/B) | 1200 | constructive algorithms, math | 63 |
| [Playing Cubes](games-and-constructive/playing-cubes/main.tz) | [257/B](https://codeforces.com/problemset/problem/257/B) | 1300 | games, greedy, implementation | 40 |
| [Simple Game](games-and-constructive/simple-game/main.tz) | [570/B](https://codeforces.com/problemset/problem/570/B) | 1300 | constructive algorithms, games, greedy, implementation, math | 60 |
| [Cards](games-and-constructive/cards/main.tz) | [626/B](https://codeforces.com/problemset/problem/626/B) | 1300 | constructive algorithms, dp, math | 46 |
| [Segments](games-and-constructive/segments/main.tz) | [909/B](https://codeforces.com/problemset/problem/909/B) | 1300 | constructive algorithms, math | 102 |
| [Lucky Permutation](games-and-constructive/lucky-permutation/main.tz) | [286/A](https://codeforces.com/problemset/problem/286/A) | 1400 | constructive algorithms, math | 21 |
| [Restoring Painting](games-and-constructive/restoring-painting/main.tz) | [675/B](https://codeforces.com/problemset/problem/675/B) | 1400 | brute force, constructive algorithms, math | 58 |
| [Mike and Cellphone](games-and-constructive/mike-and-cellphone/main.tz) | [689/A](https://codeforces.com/problemset/problem/689/A) | 1400 | brute force, constructive algorithms, implementation | 94 |
| [Maximal Binary Matrix](games-and-constructive/maximal-binary-matrix/main.tz) | [803/A](https://codeforces.com/problemset/problem/803/A) | 1400 | constructive algorithms | 157 |
| [Three Garlands](games-and-constructive/three-garlands/main.tz) | [911/C](https://codeforces.com/problemset/problem/911/C) | 1400 | brute force, constructive algorithms | 67 |
| [Train](games-and-constructive/train/main.tz) | [74/B](https://codeforces.com/problemset/problem/74/B) | 1500 | dp, games, greedy | 52 |
| [Pie Rules](games-and-constructive/pie-rules/main.tz) | [859/C](https://codeforces.com/problemset/problem/859/C) | 1500 | dp, games | 70 |
| [Plate Game](games-and-constructive/plate-game/main.tz) | [197/A](https://codeforces.com/problemset/problem/197/A) | 1600 | constructive algorithms, games, math | 95 |
| [Plus and Square Root](games-and-constructive/plus-and-square-root/main.tz) | [715/A](https://codeforces.com/problemset/problem/715/A) | 1600 | constructive algorithms, math | 5 |
| [Sequence Transformation](games-and-constructive/sequence-transformation/main.tz) | [1059/C](https://codeforces.com/problemset/problem/1059/C) | 1600 | constructive algorithms, math | 22 |
| [Vasya and Chess](games-and-constructive/vasya-and-chess/main.tz) | [493/D](https://codeforces.com/problemset/problem/493/D) | 1700 | constructive algorithms, games, math | 26 |
| [Board Game](games-and-constructive/board-game/main.tz) | [532/C](https://codeforces.com/problemset/problem/532/C) | 1700 | - | 105 |
| [Polyline](games-and-constructive/polyline/main.tz) | [617/D](https://codeforces.com/problemset/problem/617/D) | 1700 | constructive algorithms, implementation | 54 |
| [Domino (easy version)](games-and-constructive/domino-easy-version/main.tz) | [1551/D1](https://codeforces.com/problemset/problem/1551/D1) | 1700 | constructive algorithms, math | 92 |
| [Tic-tac-toe](games-and-constructive/tic-tac-toe-3-c/main.tz) | [3/C](https://codeforces.com/problemset/problem/3/C) | 1800 | brute force, games, implementation | 175 |
| [Lucky Number 2](games-and-constructive/lucky-number-2/main.tz) | [145/B](https://codeforces.com/problemset/problem/145/B) | 1800 | constructive algorithms | 73 |
| [Dot](games-and-constructive/dot/main.tz) | [69/D](https://codeforces.com/problemset/problem/69/D) | 1900 | dp, games | 35 |
| [What Has Dirichlet Got to Do with That?](games-and-constructive/what-has-dirichlet-got-to-do-with-that/main.tz) | [39/E](https://codeforces.com/problemset/problem/39/E) | 2000 | dp, games | 77 |
| [Sweets Game](games-and-constructive/sweets-game/main.tz) | [63/E](https://codeforces.com/problemset/problem/63/E) | 2000 | bitmasks, dfs and similar, dp, games, implementation | 80 |
| [Beaver Game](games-and-constructive/beaver-game/main.tz) | [78/C](https://codeforces.com/problemset/problem/78/C) | 2000 | dp, games, number theory | 93 |
| [Interesting Game](games-and-constructive/interesting-game/main.tz) | [87/C](https://codeforces.com/problemset/problem/87/C) | 2000 | dp, games, math | 55 |
| [Thanos Nim](games-and-constructive/thanos-nim/main.tz) | [1147/C](https://codeforces.com/problemset/problem/1147/C) | 2000 | games | 70 |
| [Pixels](games-and-constructive/pixels/main.tz) | [209/B](https://codeforces.com/problemset/problem/209/B) | 2100 | constructive algorithms, math | 50 |
| [Yet Another Number Game](games-and-constructive/yet-another-number-game/main.tz) | [282/D](https://codeforces.com/problemset/problem/282/D) | 2100 | dp, games | 117 |
| [Game with Powers](games-and-constructive/game-with-powers/main.tz) | [317/D](https://codeforces.com/problemset/problem/317/D) | 2300 | dp, games | 81 |
| [Collective Mindsets (medium)](games-and-constructive/collective-mindsets-medium/main.tz) | [690/A2](https://codeforces.com/problemset/problem/690/A2) | 2300 | - | 31 |
| [Flatland Fencing](games-and-constructive/flatland-fencing/main.tz) | [154/D](https://codeforces.com/problemset/problem/154/D) | 2400 | games, math | 54 |
| [Game with Strings](games-and-constructive/game-with-strings/main.tz) | [354/B](https://codeforces.com/problemset/problem/354/B) | 2400 | bitmasks, dp, games | 40 |
| [Dima and Game](games-and-constructive/dima-and-game/main.tz) | [273/E](https://codeforces.com/problemset/problem/273/E) | 2600 | dp, games | 50 |
| [Future Failure](games-and-constructive/future-failure/main.tz) | [838/C](https://codeforces.com/problemset/problem/838/C) | 2800 | dp, games | 21 |
| [Infinite Game](games-and-constructive/infinite-game/main.tz) | [1784/E](https://codeforces.com/problemset/problem/1784/E) | 3100 | brute force, combinatorics, dp, games, probabilities | 101 |

### Searching

Folder `searching`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [New Year and Hurry](searching/new-year-and-hurry/main.tz) | [750/A](https://codeforces.com/problemset/problem/750/A) | 800 | binary search, brute force, implementation, math | 52 |
| [Let's Watch Football](searching/lets-watch-football/main.tz) | [195/A](https://codeforces.com/problemset/problem/195/A) | 1000 | binary search, brute force, math | 49 |
| [Sport Mafia](searching/sport-mafia/main.tz) | [1195/B](https://codeforces.com/problemset/problem/1195/B) | 1000 | binary search, brute force, math | 53 |
| [Rank List](searching/rank-list/main.tz) | [166/A](https://codeforces.com/problemset/problem/166/A) | 1100 | binary search, implementation, sortings | 46 |
| [Benches](searching/benches/main.tz) | [1042/A](https://codeforces.com/problemset/problem/1042/A) | 1100 | binary search, implementation | 65 |
| [Squares and Segments](searching/squares-and-segments/main.tz) | [1099/B](https://codeforces.com/problemset/problem/1099/B) | 1100 | binary search, constructive algorithms, math | 63 |
| [Sanatorium](searching/sanatorium/main.tz) | [732/C](https://codeforces.com/problemset/problem/732/C) | 1200 | binary search, constructive algorithms, greedy, implementation, math | 83 |
| [Chloe and the sequence](searching/chloe-and-the-sequence/main.tz) | [743/B](https://codeforces.com/problemset/problem/743/B) | 1200 | binary search, bitmasks, constructive algorithms, implementation | 39 |
| [Two Cakes](searching/two-cakes/main.tz) | [911/B](https://codeforces.com/problemset/problem/911/B) | 1200 | binary search, brute force, implementation | 135 |
| [Planning The Expedition](searching/planning-the-expedition/main.tz) | [1011/B](https://codeforces.com/problemset/problem/1011/B) | 1200 | binary search, brute force, implementation | 31 |
| [Lucky Numbers (easy)](searching/lucky-numbers-easy/main.tz) | [96/B](https://codeforces.com/problemset/problem/96/B) | 1300 | binary search, bitmasks, brute force | 55 |
| [Funky Numbers](searching/funky-numbers/main.tz) | [192/A](https://codeforces.com/problemset/problem/192/A) | 1300 | binary search, brute force, implementation | 71 |
| [After Training](searching/after-training/main.tz) | [195/B](https://codeforces.com/problemset/problem/195/B) | 1300 | data structures, implementation, math | 29 |
| [Non-square Equation](searching/non-square-equation/main.tz) | [233/B](https://codeforces.com/problemset/problem/233/B) | 1400 | binary search, brute force, math | 48 |
| [Fly, freebies, fly!](searching/fly-freebies-fly/main.tz) | [386/B](https://codeforces.com/problemset/problem/386/B) | 1400 | binary search, brute force, implementation | 30 |
| [Balls Game](searching/balls-game/main.tz) | [430/B](https://codeforces.com/problemset/problem/430/B) | 1400 | brute force, two pointers | 18 |
| [Burning Midnight Oil](searching/burning-midnight-oil/main.tz) | [165/B](https://codeforces.com/problemset/problem/165/B) | 1500 | binary search, implementation | 56 |
| [Frodo and pillows](searching/frodo-and-pillows/main.tz) | [760/B](https://codeforces.com/problemset/problem/760/B) | 1500 | binary search, greedy | 69 |
| [Candies](searching/candies/main.tz) | [991/C](https://codeforces.com/problemset/problem/991/C) | 1500 | binary search, implementation | 69 |
| [Hamburgers](searching/hamburgers/main.tz) | [371/C](https://codeforces.com/problemset/problem/371/C) | 1600 | binary search, brute force | 31 |
| [Making Sequences is Fun](searching/making-sequences-is-fun/main.tz) | [373/B](https://codeforces.com/problemset/problem/373/B) | 1600 | binary search, implementation, math | 35 |
| [Code For 1](searching/code-for-1/main.tz) | [768/B](https://codeforces.com/problemset/problem/768/B) | 1600 | constructive algorithms, dfs and similar, divide and conquer | 33 |
| [Anton and Fairy Tale](searching/anton-and-fairy-tale/main.tz) | [785/C](https://codeforces.com/problemset/problem/785/C) | 1600 | binary search, math | 223 |
| [Really Big Numbers](searching/really-big-numbers/main.tz) | [817/C](https://codeforces.com/problemset/problem/817/C) | 1600 | binary search, brute force, dp, math | 68 |
| [Blog Photo](searching/blog-photo/main.tz) | [53/B](https://codeforces.com/problemset/problem/53/B) | 1700 | binary search, implementation | 26 |
| [Ciel and Robot](searching/ciel-and-robot/main.tz) | [321/A](https://codeforces.com/problemset/problem/321/A) | 1700 | binary search, implementation, math | 66 |
| [Color the Fence](searching/color-the-fence/main.tz) | [349/B](https://codeforces.com/problemset/problem/349/B) | 1700 | data structures, dp, greedy, implementation | 30 |
| [MUH and House of Cards](searching/muh-and-house-of-cards/main.tz) | [471/C](https://codeforces.com/problemset/problem/471/C) | 1700 | binary search, brute force, greedy, math | 28 |
| [Unfair Poll](searching/unfair-poll/main.tz) | [758/C](https://codeforces.com/problemset/problem/758/C) | 1700 | binary search, constructive algorithms, implementation, math | 111 |
| [Mr. Bender and Square](searching/mr-bender-and-square/main.tz) | [255/D](https://codeforces.com/problemset/problem/255/D) | 1800 | binary search, implementation, math | 60 |
| [Multiplication Table](searching/multiplication-table/main.tz) | [448/D](https://codeforces.com/problemset/problem/448/D) | 1800 | binary search, brute force | 127 |
| [Friends and Presents](searching/friends-and-presents/main.tz) | [483/B](https://codeforces.com/problemset/problem/483/B) | 1800 | binary search, math | 50 |
| [Fight the Monster](searching/fight-the-monster/main.tz) | [487/A](https://codeforces.com/problemset/problem/487/A) | 1800 | binary search, brute force, implementation | 46 |
| [Maximum Subsequence](searching/maximum-subsequence/main.tz) | [888/E](https://codeforces.com/problemset/problem/888/E) | 1800 | bitmasks, divide and conquer, meet-in-the-middle | 37 |
| [Digits Sequence (Hard Edition)](searching/digits-sequence-hard-edition/main.tz) | [1177/B](https://codeforces.com/problemset/problem/1177/B) | 1800 | binary search, divide and conquer, implementation | 125 |
| [Count Triangles](searching/count-triangles/main.tz) | [1355/C](https://codeforces.com/problemset/problem/1355/C) | 1800 | binary search, implementation, math, two pointers | 35 |
| [Hot Bath](searching/hot-bath/main.tz) | [126/A](https://codeforces.com/problemset/problem/126/A) | 1900 | binary search, brute force, math | 70 |
| [Number Busters](searching/number-busters/main.tz) | [382/B](https://codeforces.com/problemset/problem/382/B) | 2000 | binary search, math | 23 |
| [PolandBall and Polygon](searching/polandball-and-polygon/program.tz) | [755/D](https://codeforces.com/problemset/problem/755/D) | 2000 | data structures | 14 |
| [Hexagons](searching/hexagons/main.tz) | [615/E](https://codeforces.com/problemset/problem/615/E) | 2100 | binary search, implementation, math | 135 |
| [Vasya's Function](searching/vasyas-function/main.tz) | [837/E](https://codeforces.com/problemset/problem/837/E) | 2100 | binary search, implementation, math | 46 |
| [Sand Fortress](searching/sand-fortress/main.tz) | [985/D](https://codeforces.com/problemset/problem/985/D) | 2100 | binary search, constructive algorithms, math | 26 |
| [OpenStreetMap](searching/openstreetmap/main.tz) | [1195/E](https://codeforces.com/problemset/problem/1195/E) | 2100 | data structures, two pointers | 33 |
| [Downloading B++](searching/downloading-b/main.tz) | [883/C](https://codeforces.com/problemset/problem/883/C) | 2300 | binary search, implementation | 122 |
| [Abracadabra](searching/abracadabra/main.tz) | [161/C](https://codeforces.com/problemset/problem/161/C) | 2400 | divide and conquer | 62 |
| [Anniversary](searching/anniversary/main.tz) | [226/C](https://codeforces.com/problemset/problem/226/C) | 2400 | data structures, implementation, math, matrices, number theory | 150 |
| [Four Divisors](searching/four-divisors/main.tz) | [665/F](https://codeforces.com/problemset/problem/665/F) | 2400 | data structures, dp, math, number theory, sortings, two pointers | 27 |
| [Cutlet](searching/cutlet/main.tz) | [939/F](https://codeforces.com/problemset/problem/939/F) | 2400 | data structures, dp | 63 |
| [Lihmuf Balling](searching/lihmuf-balling/main.tz) | [1866/L](https://codeforces.com/problemset/problem/1866/L) | 2400 | binary search, brute force, math | 39 |
| [Painting Numbers](searching/painting-numbers/main.tz) | [1488/G](https://codeforces.com/problemset/problem/1488/G) | 2500 | *special, data structures, greedy, number theory | 10 |
| [Willem, Chtholly and Seniorious](searching/willem-chtholly-and-seniorious/main.tz) | [896/C](https://codeforces.com/problemset/problem/896/C) | 2600 | data structures, probabilities | 7 |
| [Paths](searching/paths/main.tz) | [870/F](https://codeforces.com/problemset/problem/870/F) | 2700 | data structures, number theory | 33 |
| [You Are Given Some Letters...](searching/you-are-given-some-letters/main.tz) | [1202/F](https://codeforces.com/problemset/problem/1202/F) | 2700 | binary search, implementation, math | 54 |
| [Karen and Neighborhood](searching/karen-and-neighborhood/main.tz) | [815/E](https://codeforces.com/problemset/problem/815/E) | 2900 | binary search, constructive algorithms, implementation | 398 |

### Geometry

Folder `geometry`.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Make a triangle!](geometry/make-a-triangle/main.tz) | [1064/A](https://codeforces.com/problemset/problem/1064/A) | 800 | brute force, geometry, math | 28 |
| [Triangle](geometry/triangle-6-a/main.tz) | [6/A](https://codeforces.com/problemset/problem/6/A) | 900 | brute force, geometry | 83 |
| [Vasily the Bear and Triangle](geometry/vasily-the-bear-and-triangle/main.tz) | [336/A](https://codeforces.com/problemset/problem/336/A) | 1000 | implementation, math | 30 |
| [Lazy Security Guard](geometry/lazy-security-guard/main.tz) | [859/B](https://codeforces.com/problemset/problem/859/B) | 1000 | brute force, geometry, math | 35 |
| [Cubical Planet](geometry/cubical-planet/main.tz) | [39/D](https://codeforces.com/problemset/problem/39/D) | 1100 | math | 59 |
| [Parallelepiped](geometry/parallelepiped/main.tz) | [224/A](https://codeforces.com/problemset/problem/224/A) | 1100 | brute force, geometry, math | 27 |
| [Wilbur and Swimming Pool](geometry/wilbur-and-swimming-pool/main.tz) | [596/A](https://codeforces.com/problemset/problem/596/A) | 1100 | geometry, implementation | 121 |
| [The Check of the Point](geometry/the-check-of-the-point/main.tz) | [683/A](https://codeforces.com/problemset/problem/683/A) | 1200 | *special, geometry | 70 |
| [Find Color](geometry/find-color/main.tz) | [40/A](https://codeforces.com/problemset/problem/40/A) | 1300 | constructive algorithms, geometry, implementation, math | 70 |
| [Where do I Turn?](geometry/where-do-i-turn/main.tz) | [227/A](https://codeforces.com/problemset/problem/227/A) | 1300 | geometry | 48 |
| [Hopscotch](geometry/hopscotch/main.tz) | [141/B](https://codeforces.com/problemset/problem/141/B) | 1400 | geometry, math | 148 |
| [Point on Spiral](geometry/point-on-spiral/main.tz) | [279/A](https://codeforces.com/problemset/problem/279/A) | 1400 | brute force, geometry, implementation | 32 |
| [Amr and Pins](geometry/amr-and-pins/main.tz) | [507/B](https://codeforces.com/problemset/problem/507/B) | 1400 | geometry, math | 37 |
| [Arpa and an exam about geometry](geometry/arpa-and-an-exam-about-geometry/main.tz) | [851/B](https://codeforces.com/problemset/problem/851/B) | 1400 | geometry, math | 46 |
| [Inscribed Figures](geometry/inscribed-figures/main.tz) | [1156/A](https://codeforces.com/problemset/problem/1156/A) | 1400 | geometry | 30 |
| [Triangle](geometry/triangle/main.tz) | [18/A](https://codeforces.com/problemset/problem/18/A) | 1500 | brute force, geometry | 63 |
| [Garage](geometry/garage/main.tz) | [1725/G](https://codeforces.com/problemset/problem/1725/G) | 1500 | binary search, geometry, math | 22 |
| [Magic Box](geometry/magic-box/main.tz) | [231/D](https://codeforces.com/problemset/problem/231/D) | 1600 | brute force, geometry | 35 |
| [Gerald's Hexagon](geometry/geralds-hexagon/main.tz) | [559/A](https://codeforces.com/problemset/problem/559/A) | 1600 | brute force, geometry, math | 26 |
| [Guard Duty (easy)](geometry/guard-duty-easy/main.tz) | [958/E1](https://codeforces.com/problemset/problem/958/E1) | 1600 | brute force, geometry, greedy, math | 51 |
| [Two Squares](geometry/two-squares/main.tz) | [993/A](https://codeforces.com/problemset/problem/993/A) | 1600 | geometry, implementation | 124 |
| [Four Segments](geometry/four-segments/main.tz) | [14/C](https://codeforces.com/problemset/problem/14/C) | 1700 | brute force, constructive algorithms, geometry, implementation, math | 110 |
| [New Year Table](geometry/new-year-table/main.tz) | [140/A](https://codeforces.com/problemset/problem/140/A) | 1700 | geometry, math | 46 |
| [White Sheet](geometry/white-sheet/main.tz) | [1216/C](https://codeforces.com/problemset/problem/1216/C) | 1700 | geometry, math | 134 |
| [Aroma's Search](geometry/aromas-search/main.tz) | [1292/B](https://codeforces.com/problemset/problem/1292/B) | 1700 | brute force, constructive algorithms, geometry, greedy, implementation | 134 |
| [Turn](geometry/turn/main.tz) | [630/M](https://codeforces.com/problemset/problem/630/M) | 1800 | geometry, math | 79 |
| [Special Olympics](geometry/special-olympics/main.tz) | [199/B](https://codeforces.com/problemset/problem/199/B) | 1900 | geometry | 140 |
| [Cupboard and Balloons](geometry/cupboard-and-balloons/main.tz) | [342/C](https://codeforces.com/problemset/problem/342/C) | 1900 | geometry | 48 |
| [Intersection](geometry/intersection/main.tz) | [21/B](https://codeforces.com/problemset/problem/21/B) | 2000 | implementation, math | 140 |
| [Vectors](geometry/vectors/main.tz) | [101/C](https://codeforces.com/problemset/problem/101/C) | 2000 | implementation, math | 226 |
| [Berland Square](geometry/berland-square/main.tz) | [40/C](https://codeforces.com/problemset/problem/40/C) | 2300 | implementation, math | 73 |
| [Hide-and-Seek](geometry/hide-and-seek/main.tz) | [32/E](https://codeforces.com/problemset/problem/32/E) | 2400 | geometry, implementation | 80 |
| [Little Elephant and Triangle](geometry/little-elephant-and-triangle/main.tz) | [220/D](https://codeforces.com/problemset/problem/220/D) | 2500 | geometry, math | 61 |
| [Billiard](geometry/billiard/main.tz) | [982/E](https://codeforces.com/problemset/problem/982/E) | 2600 | geometry, number theory | 101 |
| [Tennis Rackets](geometry/tennis-rackets/main.tz) | [308/D](https://codeforces.com/problemset/problem/308/D) | 2700 | - | 26 |
| [A Colourful Prospect](geometry/a-colourful-prospect/main.tz) | [933/C](https://codeforces.com/problemset/problem/933/C) | 2700 | geometry, graphs | 130 |
| [Contact](geometry/contact/main.tz) | [68/E](https://codeforces.com/problemset/problem/68/E) | 2900 | geometry | 184 |
