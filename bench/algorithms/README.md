# Algorithms

1136 Codeforces problems solved in tz, each checked on the official tests. Ten of them are also solved in
Rust, Go and Node, and their time is compared.

- [tz, Rust, Go, Node](#tz-rust-go-node): the ten problems in four languages.
- [All problems](#all-problems): the whole list and how to check it.

## tz, Rust, Go, Node

Each of the ten folders has `main.tz`, `main.rs`, `main.go`, `main.js` and a `README.md` with the problem,
the solution and the time. A file holds only the solution itself, one function, as on LeetCode: no `main`
and no reading of input.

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

### Is the comparison fair

The approach, the steps and the data structures of a problem are the same in all four languages. Its
README names them and lists what differs. These differences come from the languages themselves:

- **Building a string.** `+=` in tz and Node, a buffer in Go and Rust, as is usual there: `string-task`,
  `string-coloring`, `nephren-gives-a-riddle`.
- **Letters.** Going over a string gives one-letter strings in tz and Node, and numbers in Go and Rust. In
  `string-coloring` comparing letters as strings takes more than half of the time of tz.
- **Large numbers.** tz, Go and Rust have 64-bit integers. A `number` in Node is exact only up to 2⁵³, so
  `nephren-gives-a-riddle`, `greg-and-friends` and `gukiz-and-binary-operations` use `BigInt`.
- **Hash maps.** Each language uses its standard one: `Map`, `map`, `HashMap`. The keys are the same.

### How it was measured

- The time was taken on earlier versions of these solutions, complete programs with the same approach.
  Some details of the code differ. Each program solved all the official tests of its problem many
  times in a row. The time was measured inside the program, without its start and the reading of input.
- The table shows the median of five runs, December 30, 2026. In places the runs differ by 20–50%, so a
  difference under 20% counts as a tie.
- The solutions in the ten folders were checked on all 497 official tests, and every answer is right.
- tz stage1238 with `-O`, rustc 1.99.1 with `opt-level=3`, go 1.23.4, node 24.13.1. Ryzen 9 9950X3D,
  Windows 11.

The problems are retold here; the full text is behind the link in the README of each problem.

## All problems

A folder holds the solution, `main.tz`, and the tests, `cases.json`. In the ten folders above `main.tz` is
only a function, so the complete program is `program.tz`. Shared helpers are in `input.tz` (reading the
input), `lists.tz` (lists with checked indexes, tables, powers modulo a number) and `series.tz` (power
series over the number theoretic transform).

```
python bench/algorithms/run.py [--debug] [problem ...]
```

It builds every program and runs it on its tests. `--debug` builds without `-O` and checks the owners of
every value while the program runs. The compiler is `build/bin/tz.exe`, or the one in the variable
`TZ_EXE`.

The tests come from the dataset [open-r1/codeforces](https://huggingface.co/datasets/open-r1/codeforces),
license CC BY 4.0. Very large tests are left out.

| Problem | Codeforces | Rating | Tags | Tests |
|---|---|---|---|---|
| [Watermelon](watermelon/main.tz) | [4/A](https://codeforces.com/problemset/problem/4/A) | 800 | brute force, math | 20 |
| [Die Roll](die-roll/main.tz) | [9/A](https://codeforces.com/problemset/problem/9/A) | 800 | math, probabilities | 36 |
| [Super Agent](super-agent/main.tz) | [12/A](https://codeforces.com/problemset/problem/12/A) | 800 | implementation | 40 |
| [Borze](borze/main.tz) | [32/B](https://codeforces.com/problemset/problem/32/B) | 800 | expression parsing, implementation | 30 |
| [Translation](translation/main.tz) | [41/A](https://codeforces.com/problemset/problem/41/A) | 800 | implementation, strings | 46 |
| [Ball Game](ball-game/main.tz) | [46/A](https://codeforces.com/problemset/problem/46/A) | 800 | brute force, implementation | 33 |
| [Triangular numbers](triangular-numbers/main.tz) | [47/A](https://codeforces.com/problemset/problem/47/A) | 800 | brute force, math | 71 |
| [Sleuth](sleuth/main.tz) | [49/A](https://codeforces.com/problemset/problem/49/A) | 800 | implementation | 35 |
| [Domino piling](domino-piling/main.tz) | [50/A](https://codeforces.com/problemset/problem/50/A) | 800 | greedy, math | 35 |
| [Word](word/main.tz) | [59/A](https://codeforces.com/problemset/problem/59/A) | 800 | implementation, strings | 30 |
| [Ultra-Fast Mathematician](ultra-fast-mathematician/main.tz) | [61/A](https://codeforces.com/problemset/problem/61/A) | 800 | implementation | 102 |
| [Panoramix's Prediction](panoramixs-prediction/main.tz) | [80/A](https://codeforces.com/problemset/problem/80/A) | 800 | brute force | 45 |
| [Chips](chips/main.tz) | [92/A](https://codeforces.com/problemset/problem/92/A) | 800 | implementation, math | 25 |
| [Blackjack](blackjack/main.tz) | [104/A](https://codeforces.com/problemset/problem/104/A) | 800 | implementation | 25 |
| [Nearly Lucky Number](nearly-lucky-number/main.tz) | [110/A](https://codeforces.com/problemset/problem/110/A) | 800 | implementation | 34 |
| [Petya and Strings](petya-and-strings/main.tz) | [112/A](https://codeforces.com/problemset/problem/112/A) | 800 | implementation, strings | 53 |
| [Epic Game](epic-game/main.tz) | [119/A](https://codeforces.com/problemset/problem/119/A) | 800 | implementation | 45 |
| [Presents](presents/main.tz) | [136/A](https://codeforces.com/problemset/problem/136/A) | 800 | implementation | 101 |
| [Amusing Joke](amusing-joke/main.tz) | [141/A](https://codeforces.com/problemset/problem/141/A) | 800 | implementation, sortings, strings | 54 |
| [Arrival of the General](arrival-of-the-general/main.tz) | [144/A](https://codeforces.com/problemset/problem/144/A) | 800 | implementation | 39 |
| [Lucky Ticket](lucky-ticket/main.tz) | [146/A](https://codeforces.com/problemset/problem/146/A) | 800 | implementation | 46 |
| [Insomnia cure](insomnia-cure/main.tz) | [148/A](https://codeforces.com/problemset/problem/148/A) | 800 | constructive algorithms, implementation, math | 40 |
| [Soft Drinking](soft-drinking/main.tz) | [151/A](https://codeforces.com/problemset/problem/151/A) | 800 | implementation, math | 27 |
| [Next Round](next-round/main.tz) | [158/A](https://codeforces.com/problemset/problem/158/A) | 800 | *special, implementation | 50 |
| [Good Matrix Elements](good-matrix-elements/main.tz) | [177/A1](https://codeforces.com/problemset/problem/177/A1) | 800 | implementation | 17 |
| [LLPS](llps/main.tz) | [202/A](https://codeforces.com/problemset/problem/202/A) | 800 | binary search, bitmasks, brute force, greedy, implementation, strings | 54 |
| [System of Equations](system-of-equations/main.tz) | [214/A](https://codeforces.com/problemset/problem/214/A) | 800 | brute force | 54 |
| [Is your horseshoe on the other hoof?](is-your-horseshoe-on-the-other-hoof/main.tz) | [228/A](https://codeforces.com/problemset/problem/228/A) | 800 | implementation | 34 |
| [Perfect Permutation](perfect-permutation/main.tz) | [233/A](https://codeforces.com/problemset/problem/233/A) | 800 | implementation, math | 30 |
| [Boy or Girl](boy-or-girl/main.tz) | [236/A](https://codeforces.com/problemset/problem/236/A) | 800 | brute force, implementation, strings | 85 |
| [Greg's Workout](gregs-workout/main.tz) | [255/A](https://codeforces.com/problemset/problem/255/A) | 800 | implementation | 61 |
| [Beautiful Matrix](beautiful-matrix/main.tz) | [263/A](https://codeforces.com/problemset/problem/263/A) | 800 | implementation | 25 |
| [Colorful Stones (Simplified Edition)](colorful-stones-simplified-edition/main.tz) | [265/A](https://codeforces.com/problemset/problem/265/A) | 800 | implementation | 19 |
| [Stones on the Table](stones-on-the-table/main.tz) | [266/A](https://codeforces.com/problemset/problem/266/A) | 800 | implementation | 34 |
| [Queue at the School](queue-at-the-school/main.tz) | [266/B](https://codeforces.com/problemset/problem/266/B) | 800 | constructive algorithms, graph matchings, implementation, shortest paths | 44 |
| [Games](games/main.tz) | [268/A](https://codeforces.com/problemset/problem/268/A) | 800 | brute force | 31 |
| [Beautiful Year](beautiful-year/main.tz) | [271/A](https://codeforces.com/problemset/problem/271/A) | 800 | brute force | 27 |
| [Cakeminator](cakeminator/main.tz) | [330/A](https://codeforces.com/problemset/problem/330/A) | 800 | brute force, implementation | 42 |
| [Helpful Maths](helpful-maths/main.tz) | [339/A](https://codeforces.com/problemset/problem/339/A) | 800 | greedy, implementation, sortings, strings | 21 |
| [Soroban](soroban/main.tz) | [363/A](https://codeforces.com/problemset/problem/363/A) | 800 | implementation | 36 |
| [Playing with Dice](playing-with-dice/main.tz) | [378/A](https://codeforces.com/problemset/problem/378/A) | 800 | brute force | 38 |
| [Coder](coder/main.tz) | [384/A](https://codeforces.com/problemset/problem/384/A) | 800 | implementation | 8 |
| [Password Check](password-check/main.tz) | [411/A](https://codeforces.com/problemset/problem/411/A) | 800 | *special, implementation | 81 |
| [Sereja and Mugs](sereja-and-mugs/main.tz) | [426/A](https://codeforces.com/problemset/problem/426/A) | 800 | implementation | 42 |
| [Rewards](rewards/main.tz) | [448/A](https://codeforces.com/problemset/problem/448/A) | 800 | implementation | 25 |
| [Calculating Function](calculating-function/main.tz) | [486/A](https://codeforces.com/problemset/problem/486/A) | 800 | implementation, math | 39 |
| [Vanya and Cubes](vanya-and-cubes/main.tz) | [492/A](https://codeforces.com/problemset/problem/492/A) | 800 | implementation | 25 |
| [Fox And Snake](fox-and-snake/main.tz) | [510/A](https://codeforces.com/problemset/problem/510/A) | 800 | implementation | 28 |
| [Game](game/main.tz) | [513/A](https://codeforces.com/problemset/problem/513/A) | 800 | constructive algorithms, math | 20 |
| [Pangram](pangram/main.tz) | [520/A](https://codeforces.com/problemset/problem/520/A) | 800 | implementation, strings | 59 |
| [Soldier and Bananas](soldier-and-bananas/main.tz) | [546/A](https://codeforces.com/problemset/problem/546/A) | 800 | brute force, implementation, math | 15 |
| [Vasya the Hipster](vasya-the-hipster/main.tz) | [581/A](https://codeforces.com/problemset/problem/581/A) | 800 | implementation, math | 30 |
| [Patrick and Shopping](patrick-and-shopping/main.tz) | [599/A](https://codeforces.com/problemset/problem/599/A) | 800 | implementation | 21 |
| [Elephant](elephant/main.tz) | [617/A](https://codeforces.com/problemset/problem/617/A) | 800 | math | 34 |
| [Slime Combining](slime-combining/main.tz) | [618/A](https://codeforces.com/problemset/problem/618/A) | 800 | implementation | 27 |
| [Professor GukiZ's Robot](professor-gukizs-robot/main.tz) | [620/A](https://codeforces.com/problemset/problem/620/A) | 800 | implementation, math | 75 |
| [Bear and Reverse Radewoosh](bear-and-reverse-radewoosh/main.tz) | [658/A](https://codeforces.com/problemset/problem/658/A) | 800 | implementation | 29 |
| [Complicated GCD](complicated-gcd/main.tz) | [664/A](https://codeforces.com/problemset/problem/664/A) | 800 | math, number theory | 28 |
| [Little Artem and Presents](little-artem-and-presents/main.tz) | [669/A](https://codeforces.com/problemset/problem/669/A) | 800 | math | 26 |
| [Summer Camp](summer-camp/main.tz) | [672/A](https://codeforces.com/problemset/problem/672/A) | 800 | implementation | 37 |
| [Bear and Game](bear-and-game/main.tz) | [673/A](https://codeforces.com/problemset/problem/673/A) | 800 | implementation | 34 |
| [Nicholas and Permutation](nicholas-and-permutation/main.tz) | [676/A](https://codeforces.com/problemset/problem/676/A) | 800 | constructive algorithms, implementation | 159 |
| [Johny Likes Numbers](johny-likes-numbers/main.tz) | [678/A](https://codeforces.com/problemset/problem/678/A) | 800 | implementation, math | 37 |
| [Bear and Five Cards](bear-and-five-cards/main.tz) | [680/A](https://codeforces.com/problemset/problem/680/A) | 800 | constructive algorithms, implementation | 48 |
| [Mishka and Game](mishka-and-game/main.tz) | [703/A](https://codeforces.com/problemset/problem/703/A) | 800 | implementation | 69 |
| [Hulk](hulk/main.tz) | [705/A](https://codeforces.com/problemset/problem/705/A) | 800 | implementation | 21 |
| [King Moves](king-moves/main.tz) | [710/A](https://codeforces.com/problemset/problem/710/A) | 800 | implementation | 24 |
| [One-dimensional Japanese Crossword](one-dimensional-japanese-crossword/main.tz) | [721/A](https://codeforces.com/problemset/problem/721/A) | 800 | implementation | 54 |
| [The New Year: Meeting Friends](the-new-year-meeting-friends/main.tz) | [723/A](https://codeforces.com/problemset/problem/723/A) | 800 | implementation, math, sortings | 48 |
| [Night at the Museum](night-at-the-museum/main.tz) | [731/A](https://codeforces.com/problemset/problem/731/A) | 800 | implementation, strings | 44 |
| [Buy a Shovel](buy-a-shovel/main.tz) | [732/A](https://codeforces.com/problemset/problem/732/A) | 800 | brute force, constructive algorithms, implementation, math | 54 |
| [Anton and Digits](anton-and-digits/main.tz) | [734/B](https://codeforces.com/problemset/problem/734/B) | 800 | brute force, greedy, implementation, math | 60 |
| [Ostap and Grasshopper](ostap-and-grasshopper/main.tz) | [735/A](https://codeforces.com/problemset/problem/735/A) | 800 | implementation, strings | 83 |
| [Compote](compote/main.tz) | [746/A](https://codeforces.com/problemset/problem/746/A) | 800 | implementation, math | 84 |
| [Display Size](display-size/main.tz) | [747/A](https://codeforces.com/problemset/problem/747/A) | 800 | brute force, math | 43 |
| [Santa Claus and a Place in a Class](santa-claus-and-a-place-in-a-class/main.tz) | [748/A](https://codeforces.com/problemset/problem/748/A) | 800 | implementation, math | 46 |
| [Bachgold Problem](bachgold-problem/main.tz) | [749/A](https://codeforces.com/problemset/problem/749/A) | 800 | greedy, implementation, math, number theory | 29 |
| [New Year and Hurry](new-year-and-hurry/main.tz) | [750/A](https://codeforces.com/problemset/problem/750/A) | 800 | binary search, brute force, implementation, math | 52 |
| [Petr and a calendar](petr-and-a-calendar/main.tz) | [760/A](https://codeforces.com/problemset/problem/760/A) | 800 | implementation, math | 104 |
| [Taymyr is calling you](taymyr-is-calling-you/main.tz) | [764/A](https://codeforces.com/problemset/problem/764/A) | 800 | brute force, implementation, math | 32 |
| [Year of University Entrance](year-of-university-entrance/main.tz) | [769/A](https://codeforces.com/problemset/problem/769/A) | 800 | *special, implementation, sortings | 45 |
| [Bear and Big Brother](bear-and-big-brother/main.tz) | [791/A](https://codeforces.com/problemset/problem/791/A) | 800 | implementation | 62 |
| [Buying A House](buying-a-house/main.tz) | [796/A](https://codeforces.com/problemset/problem/796/A) | 800 | brute force, implementation | 58 |
| [Vladik and Courtesy](vladik-and-courtesy/main.tz) | [811/A](https://codeforces.com/problemset/problem/811/A) | 800 | brute force, implementation | 42 |
| [Diplomas and Certificates](diplomas-and-certificates/main.tz) | [818/A](https://codeforces.com/problemset/problem/818/A) | 800 | implementation, math | 44 |
| [I'm bored with life](im-bored-with-life/main.tz) | [822/A](https://codeforces.com/problemset/problem/822/A) | 800 | implementation, math, number theory | 59 |
| [Sasha and Sticks](sasha-and-sticks/main.tz) | [832/A](https://codeforces.com/problemset/problem/832/A) | 800 | games, math | 62 |
| [Key races](key-races/main.tz) | [835/A](https://codeforces.com/problemset/problem/835/A) | 800 | math | 32 |
| [Text Volume](text-volume/main.tz) | [837/A](https://codeforces.com/problemset/problem/837/A) | 800 | implementation | 29 |
| [Arpa and a research in Mexican wave](arpa-and-a-research-in-mexican-wave/main.tz) | [851/A](https://codeforces.com/problemset/problem/851/A) | 800 | implementation, math | 166 |
| [Fraction](fraction/main.tz) | [854/A](https://codeforces.com/problemset/problem/854/A) | 800 | brute force, constructive algorithms, math | 26 |
| [Declined Finalists](declined-finalists/main.tz) | [859/A](https://codeforces.com/problemset/problem/859/A) | 800 | greedy, implementation | 25 |
| [Between the Offices](between-the-offices/main.tz) | [867/A](https://codeforces.com/problemset/problem/867/A) | 800 | implementation | 34 |
| [QAQ](qaq/main.tz) | [894/A](https://codeforces.com/problemset/problem/894/A) | 800 | brute force, dp | 43 |
| [New Year and Counting Cards](new-year-and-counting-cards/main.tz) | [908/A](https://codeforces.com/problemset/problem/908/A) | 800 | brute force, implementation | 38 |
| [The Way to Home](the-way-to-home/main.tz) | [910/A](https://codeforces.com/problemset/problem/910/A) | 800 | dfs and similar, dp, greedy, implementation | 63 |
| [Tricky Alchemy](tricky-alchemy/main.tz) | [912/A](https://codeforces.com/problemset/problem/912/A) | 800 | implementation | 38 |
| [Eleven](eleven/main.tz) | [918/A](https://codeforces.com/problemset/problem/918/A) | 800 | brute force, implementation | 18 |
| [Friends Meeting](friends-meeting/main.tz) | [931/A](https://codeforces.com/problemset/problem/931/A) | 800 | brute force, greedy, implementation, math | 40 |
| [Fafa and his Company](fafa-and-his-company/main.tz) | [935/A](https://codeforces.com/problemset/problem/935/A) | 800 | brute force, implementation | 33 |
| [Olympiad](olympiad/main.tz) | [937/A](https://codeforces.com/problemset/problem/937/A) | 800 | implementation, sortings | 21 |
| [Word Correction](word-correction/main.tz) | [938/A](https://codeforces.com/problemset/problem/938/A) | 800 | implementation | 49 |
| [Partition](partition/main.tz) | [946/A](https://codeforces.com/problemset/problem/946/A) | 800 | greedy | 72 |
| [Left-handers, Right-handers and Ambidexters](left-handers-right-handers-and-ambidexters/main.tz) | [950/A](https://codeforces.com/problemset/problem/950/A) | 800 | implementation, math | 79 |
| [Quirky Quantifiers](quirky-quantifiers/main.tz) | [952/A](https://codeforces.com/problemset/problem/952/A) | 800 | math | 30 |
| [Mahmoud and Ehab and the even-odd game](mahmoud-and-ehab-and-the-even-odd-game/main.tz) | [959/A](https://codeforces.com/problemset/problem/959/A) | 800 | games, math | 20 |
| [Splits](splits/main.tz) | [964/A](https://codeforces.com/problemset/problem/964/A) | 800 | math | 63 |
| [Paper Airplanes](paper-airplanes/main.tz) | [965/A](https://codeforces.com/problemset/problem/965/A) | 800 | math | 18 |
| [Fingerprints](fingerprints/main.tz) | [994/A](https://codeforces.com/problemset/problem/994/A) | 800 | implementation | 31 |
| [Hit the Lottery](hit-the-lottery/main.tz) | [996/A](https://codeforces.com/problemset/problem/996/A) | 800 | dp, greedy | 49 |
| [Mishka and Contest](mishka-and-contest/main.tz) | [999/A](https://codeforces.com/problemset/problem/999/A) | 800 | brute force, implementation | 48 |
| [Polycarp's Pockets](polycarps-pockets/main.tz) | [1003/A](https://codeforces.com/problemset/problem/1003/A) | 800 | implementation | 37 |
| [Piles With Stones](piles-with-stones/main.tz) | [1013/A](https://codeforces.com/problemset/problem/1013/A) | 800 | math | 91 |
| [Golden Plate](golden-plate/main.tz) | [1031/A](https://codeforces.com/problemset/problem/1031/A) | 800 | implementation, math | 26 |
| [Elections](elections/main.tz) | [1043/A](https://codeforces.com/problemset/problem/1043/A) | 800 | implementation, math | 47 |
| [Elevator or Stairs?](elevator-or-stairs/main.tz) | [1054/A](https://codeforces.com/problemset/problem/1054/A) | 800 | implementation | 61 |
| [Phone Numbers](phone-numbers/main.tz) | [1060/A](https://codeforces.com/problemset/problem/1060/A) | 800 | brute force | 99 |
| [Coins](coins/main.tz) | [1061/A](https://codeforces.com/problemset/problem/1061/A) | 800 | greedy, implementation, math | 55 |
| [Make a triangle!](make-a-triangle/main.tz) | [1064/A](https://codeforces.com/problemset/problem/1064/A) | 800 | brute force, geometry, math | 28 |
| [The King's Race](the-kings-race/main.tz) | [1075/A](https://codeforces.com/problemset/problem/1075/A) | 800 | implementation, math | 38 |
| [Petya and Origami](petya-and-origami/main.tz) | [1080/A](https://codeforces.com/problemset/problem/1080/A) | 800 | math | 34 |
| [Definite Game](definite-game/main.tz) | [1081/A](https://codeforces.com/problemset/problem/1081/A) | 800 | constructive algorithms, math | 54 |
| [Right-Left Cipher](right-left-cipher/main.tz) | [1085/A](https://codeforces.com/problemset/problem/1085/A) | 800 | implementation, strings | 15 |
| [New Year and the Christmas Ornament](new-year-and-the-christmas-ornament/main.tz) | [1091/A](https://codeforces.com/problemset/problem/1091/A) | 800 | brute force, implementation, math | 42 |
| [Teams Forming](teams-forming/main.tz) | [1092/B](https://codeforces.com/problemset/problem/1092/B) | 800 | sortings | 16 |
| [Gennady and a Card Game](gennady-and-a-card-game/main.tz) | [1097/A](https://codeforces.com/problemset/problem/1097/A) | 800 | brute force, implementation | 28 |
| [Snowball](snowball/main.tz) | [1099/A](https://codeforces.com/problemset/problem/1099/A) | 800 | implementation | 58 |
| [Integer Sequence Dividing](integer-sequence-dividing/main.tz) | [1102/A](https://codeforces.com/problemset/problem/1102/A) | 800 | math | 54 |
| [Got Any Grapes?](got-any-grapes/main.tz) | [1114/A](https://codeforces.com/problemset/problem/1114/A) | 800 | brute force, greedy, implementation | 94 |
| [Sea Battle](sea-battle/main.tz) | [1131/A](https://codeforces.com/problemset/problem/1131/A) | 800 | math | 22 |
| [Love "A"](love-a/main.tz) | [1146/A](https://codeforces.com/problemset/problem/1146/A) | 800 | implementation, strings | 19 |
| [Another One Bites The Dust](another-one-bites-the-dust/main.tz) | [1148/A](https://codeforces.com/problemset/problem/1148/A) | 800 | greedy | 57 |
| [Stock Arbitraging](stock-arbitraging/main.tz) | [1150/A](https://codeforces.com/problemset/problem/1150/A) | 800 | greedy, implementation | 124 |
| [A pile of stones](a-pile-of-stones/main.tz) | [1159/A](https://codeforces.com/problemset/problem/1159/A) | 800 | implementation, math | 82 |
| [Zoning Restrictions Again](zoning-restrictions-again/main.tz) | [1162/A](https://codeforces.com/problemset/problem/1162/A) | 800 | implementation | 29 |
| [Nauuo and Votes](nauuo-and-votes/main.tz) | [1173/A](https://codeforces.com/problemset/problem/1173/A) | 800 | greedy | 114 |
| [Alex and a Rhombus](alex-and-a-rhombus/main.tz) | [1180/A](https://codeforces.com/problemset/problem/1180/A) | 800 | dp, implementation, math | 60 |
| [Nearest Interesting Number](nearest-interesting-number/main.tz) | [1183/A](https://codeforces.com/problemset/problem/1183/A) | 800 | implementation | 28 |
| [Ropewalkers](ropewalkers/main.tz) | [1185/A](https://codeforces.com/problemset/problem/1185/A) | 800 | math | 49 |
| [Vus the Cossack and a Contest](vus-the-cossack-and-a-contest/main.tz) | [1186/A](https://codeforces.com/problemset/problem/1186/A) | 800 | implementation | 25 |
| [Tokitsukaze and Enhancement](tokitsukaze-and-enhancement/main.tz) | [1191/A](https://codeforces.com/problemset/problem/1191/A) | 800 | brute force | 21 |
| [Paint the Numbers](paint-the-numbers/main.tz) | [1209/A](https://codeforces.com/problemset/problem/1209/A) | 800 | greedy, implementation, math | 21 |
| [Distinct Digits](distinct-digits/main.tz) | [1228/A](https://codeforces.com/problemset/problem/1228/A) | 800 | brute force, implementation | 19 |
| [Dawid and Bags of Candies](dawid-and-bags-of-candies/main.tz) | [1230/A](https://codeforces.com/problemset/problem/1230/A) | 800 | brute force, implementation | 70 |
| [Suits](suits/main.tz) | [1271/A](https://codeforces.com/problemset/problem/1271/A) | 800 | brute force, greedy, math | 61 |
| [Dislike of Threes](dislike-of-threes/main.tz) | [1560/A](https://codeforces.com/problemset/problem/1560/A) | 800 | implementation | 27 |
| [Accumulation of Dominoes](accumulation-of-dominoes/main.tz) | [1725/A](https://codeforces.com/problemset/problem/1725/A) | 800 | math | 18 |
| [Узкая дорога](1769-a/main.tz) | [1769/A](https://codeforces.com/problemset/problem/1769/A) | 800 | *special, math | 26 |
| [A+B?](a-b/main.tz) | [1772/A](https://codeforces.com/problemset/problem/1772/A) | 800 | implementation | 29 |
| [Destroyer](destroyer/main.tz) | [1836/A](https://codeforces.com/problemset/problem/1836/A) | 800 | implementation, sortings | 22 |
| [Triangle](triangle-6-a/main.tz) | [6/A](https://codeforces.com/problemset/problem/6/A) | 900 | brute force, geometry | 83 |
| [Burglar and Matches](burglar-and-matches/main.tz) | [16/B](https://codeforces.com/problemset/problem/16/B) | 900 | greedy, implementation, sortings | 49 |
| [Almost Prime](almost-prime/main.tz) | [26/A](https://codeforces.com/problemset/problem/26/A) | 900 | number theory | 23 |
| [Sale](sale/main.tz) | [34/B](https://codeforces.com/problemset/problem/34/B) | 900 | greedy, sortings | 25 |
| [Codecraft III](codecraft-iii/main.tz) | [45/A](https://codeforces.com/problemset/problem/45/A) | 900 | implementation | 25 |
| [Rock-paper-scissors](rock-paper-scissors/main.tz) | [48/A](https://codeforces.com/problemset/problem/48/A) | 900 | implementation, schedules | 27 |
| [Toy Army](toy-army/main.tz) | [84/A](https://codeforces.com/problemset/problem/84/A) | 900 | math, number theory | 23 |
| [Restoring Password](restoring-password/main.tz) | [94/A](https://codeforces.com/problemset/problem/94/A) | 900 | implementation, strings | 50 |
| [Football](football/main.tz) | [96/A](https://codeforces.com/problemset/problem/96/A) | 900 | implementation, strings | 44 |
| [HQ9+](hq9/main.tz) | [133/A](https://codeforces.com/problemset/problem/133/A) | 900 | implementation | 85 |
| [Business trip](business-trip/main.tz) | [149/A](https://codeforces.com/problemset/problem/149/A) | 900 | greedy, implementation, sortings | 39 |
| [Twins](twins/main.tz) | [160/A](https://codeforces.com/problemset/problem/160/A) | 900 | greedy, sortings | 29 |
| [Wizards and Demonstration](wizards-and-demonstration/main.tz) | [168/A](https://codeforces.com/problemset/problem/168/A) | 900 | implementation, math | 43 |
| [Exams](exams/main.tz) | [194/A](https://codeforces.com/problemset/problem/194/A) | 900 | implementation, math | 38 |
| [Dubstep](dubstep/main.tz) | [208/A](https://codeforces.com/problemset/problem/208/A) | 900 | strings | 71 |
| [Lights Out](lights-out/main.tz) | [275/A](https://codeforces.com/problemset/problem/275/A) | 900 | implementation | 33 |
| [Ilya and Bank Account](ilya-and-bank-account/main.tz) | [313/A](https://codeforces.com/problemset/problem/313/A) | 900 | implementation, number theory | 47 |
| [Even Odds](even-odds/main.tz) | [318/A](https://codeforces.com/problemset/problem/318/A) | 900 | math | 25 |
| [Magic Numbers](magic-numbers/main.tz) | [320/A](https://codeforces.com/problemset/problem/320/A) | 900 | brute force, greedy | 47 |
| [Puzzles](puzzles/main.tz) | [337/A](https://codeforces.com/problemset/problem/337/A) | 900 | greedy | 18 |
| [Collecting Beats is Fun](collecting-beats-is-fun/main.tz) | [373/A](https://codeforces.com/problemset/problem/373/A) | 900 | implementation | 27 |
| [George and Sleep](george-and-sleep/main.tz) | [387/A](https://codeforces.com/problemset/problem/387/A) | 900 | implementation | 47 |
| [Gravity Flip](gravity-flip/main.tz) | [405/A](https://codeforces.com/problemset/problem/405/A) | 900 | greedy, implementation, sortings | 32 |
| [Mashmokh and Lights](mashmokh-and-lights/main.tz) | [415/A](https://codeforces.com/problemset/problem/415/A) | 900 | implementation | 31 |
| [Squats](squats/main.tz) | [424/A](https://codeforces.com/problemset/problem/424/A) | 900 | implementation | 32 |
| [Devu, the Singer and Churu, the Joker](devu-the-singer-and-churu-the-joker/main.tz) | [439/A](https://codeforces.com/problemset/problem/439/A) | 900 | greedy, implementation | 26 |
| [Game With Sticks](game-with-sticks/main.tz) | [451/A](https://codeforces.com/problemset/problem/451/A) | 900 | implementation | 28 |
| [Vasya and Socks](vasya-and-socks/main.tz) | [460/A](https://codeforces.com/problemset/problem/460/A) | 900 | brute force, implementation, math | 26 |
| [inc ARG](inc-arg/main.tz) | [465/A](https://codeforces.com/problemset/problem/465/A) | 900 | implementation | 33 |
| [Keyboard](keyboard/main.tz) | [474/A](https://codeforces.com/problemset/problem/474/A) | 900 | implementation | 31 |
| [Minimum Difficulty](minimum-difficulty/main.tz) | [496/A](https://codeforces.com/problemset/problem/496/A) | 900 | brute force, implementation, math | 19 |
| [Contest](contest/main.tz) | [501/A](https://codeforces.com/problemset/problem/501/A) | 900 | implementation | 40 |
| [A and B and Chess](a-and-b-and-chess/main.tz) | [519/A](https://codeforces.com/problemset/problem/519/A) | 900 | implementation | 65 |
| [Kyoya and Photobooks](kyoya-and-photobooks/main.tz) | [554/A](https://codeforces.com/problemset/problem/554/A) | 900 | brute force, math, strings | 33 |
| [Alena's Schedule](alenas-schedule/main.tz) | [586/A](https://codeforces.com/problemset/problem/586/A) | 900 | implementation | 60 |
| [New Year and Days](new-year-and-days/main.tz) | [611/A](https://codeforces.com/problemset/problem/611/A) | 900 | implementation | 38 |
| [The Time](the-time/main.tz) | [622/B](https://codeforces.com/problemset/problem/622/B) | 900 | implementation | 59 |
| [Bear and Three Balls](bear-and-three-balls/main.tz) | [653/A](https://codeforces.com/problemset/problem/653/A) | 900 | brute force, implementation, sortings | 84 |
| [Holidays](holidays/main.tz) | [670/A](https://codeforces.com/problemset/problem/670/A) | 900 | brute force, constructive algorithms, greedy, math | 198 |
| [Pineapple Incident](pineapple-incident/main.tz) | [697/A](https://codeforces.com/problemset/problem/697/A) | 900 | implementation, math | 95 |
| [Interview with Oleg](interview-with-oleg/main.tz) | [729/A](https://codeforces.com/problemset/problem/729/A) | 900 | implementation, strings | 48 |
| [Hongcow Learns the Cyclic Shift](hongcow-learns-the-cyclic-shift/main.tz) | [745/A](https://codeforces.com/problemset/problem/745/A) | 900 | implementation, strings | 28 |
| [Lucky Year](lucky-year/main.tz) | [808/A](https://codeforces.com/problemset/problem/808/A) | 900 | implementation | 271 |
| [Straight «A»](straight-a/main.tz) | [810/A](https://codeforces.com/problemset/problem/810/A) | 900 | implementation, math | 106 |
| [Mister B and Book Reading](mister-b-and-book-reading/main.tz) | [820/A](https://codeforces.com/problemset/problem/820/A) | 900 | implementation | 110 |
| [The Useless Toy](the-useless-toy/main.tz) | [834/A](https://codeforces.com/problemset/problem/834/A) | 900 | implementation | 47 |
| [Arya and Bran](arya-and-bran/main.tz) | [839/A](https://codeforces.com/problemset/problem/839/A) | 900 | implementation | 60 |
| [Generous Kefa](generous-kefa/main.tz) | [841/A](https://codeforces.com/problemset/problem/841/A) | 900 | brute force, implementation | 114 |
| [Quasi-palindrome](quasi-palindrome/main.tz) | [863/A](https://codeforces.com/problemset/problem/863/A) | 900 | brute force, implementation | 44 |
| [Bark to Unlock](bark-to-unlock/main.tz) | [868/A](https://codeforces.com/problemset/problem/868/A) | 900 | brute force, implementation, strings | 90 |
| [Search for Pretty Integers](search-for-pretty-integers/main.tz) | [870/A](https://codeforces.com/problemset/problem/870/A) | 900 | brute force, implementation | 52 |
| [Trip For Meal](trip-for-meal/main.tz) | [876/A](https://codeforces.com/problemset/problem/876/A) | 900 | math | 48 |
| [Chess For Three](chess-for-three/main.tz) | [893/A](https://codeforces.com/problemset/problem/893/A) | 900 | implementation | 37 |
| [Modular Exponentiation](modular-exponentiation/main.tz) | [913/A](https://codeforces.com/problemset/problem/913/A) | 900 | implementation, math | 49 |
| [Garden](garden/main.tz) | [915/A](https://codeforces.com/problemset/problem/915/A) | 900 | implementation | 83 |
| [Jamie and Alarm Snooze](jamie-and-alarm-snooze/main.tz) | [916/A](https://codeforces.com/problemset/problem/916/A) | 900 | brute force, implementation, math | 254 |
| [Links and Pearls](links-and-pearls/main.tz) | [980/A](https://codeforces.com/problemset/problem/980/A) | 900 | implementation, math | 69 |
| [Antipalindrome](antipalindrome/main.tz) | [981/A](https://codeforces.com/problemset/problem/981/A) | 900 | brute force, implementation, strings | 133 |
| [A Blend of Springtime](a-blend-of-springtime/main.tz) | [989/A](https://codeforces.com/problemset/problem/989/A) | 900 | implementation, strings | 37 |
| [Getting an A](getting-an-a/main.tz) | [991/B](https://codeforces.com/problemset/problem/991/B) | 900 | greedy, sortings | 61 |
| [Reversing Encryption](reversing-encryption/main.tz) | [999/B](https://codeforces.com/problemset/problem/999/B) | 900 | implementation | 20 |
| [Romaji](romaji/main.tz) | [1008/A](https://codeforces.com/problemset/problem/1008/A) | 900 | implementation, strings | 57 |
| [Stages](stages/main.tz) | [1011/A](https://codeforces.com/problemset/problem/1011/A) | 900 | greedy, implementation, sortings | 29 |
| [Kitchen Utensils](kitchen-utensils/main.tz) | [1032/A](https://codeforces.com/problemset/problem/1032/A) | 900 | - | 23 |
| [Sasha and His Trip](sasha-and-his-trip/main.tz) | [1113/A](https://codeforces.com/problemset/problem/1113/A) | 900 | dp, greedy, math | 26 |
| [Eating Soup](eating-soup/main.tz) | [1163/A](https://codeforces.com/problemset/problem/1163/A) | 900 | greedy, math | 54 |
| [Circle Metro](circle-metro/main.tz) | [1169/A](https://codeforces.com/problemset/problem/1169/A) | 900 | implementation, math | 85 |
| [Contest for Robots](contest-for-robots/main.tz) | [1321/A](https://codeforces.com/problemset/problem/1321/A) | 900 | greedy | 29 |
| [Unique Number](unique-number/main.tz) | [1462/C](https://codeforces.com/problemset/problem/1462/C) | 900 | brute force, greedy, math | 23 |
| [Theatre Square](theatre-square/main.tz) | [1/A](https://codeforces.com/problemset/problem/1/A) | 1000 | math | 20 |
| [Numbers](numbers-13-a/main.tz) | [13/A](https://codeforces.com/problemset/problem/13/A) | 1000 | implementation, math | 99 |
| [Noldbach problem](noldbach-problem/main.tz) | [17/A](https://codeforces.com/problemset/problem/17/A) | 1000 | brute force, math, number theory | 35 |
| [Chat room](chat-room/main.tz) | [58/A](https://codeforces.com/problemset/problem/58/A) | 1000 | greedy, strings | 40 |
| [Life Without Zeros](life-without-zeros/main.tz) | [75/A](https://codeforces.com/problemset/problem/75/A) | 1000 | implementation | 43 |
| [Cableway](cableway/main.tz) | [90/A](https://codeforces.com/problemset/problem/90/A) | 1000 | greedy, math | 55 |
| [Card Game](card-game/main.tz) | [106/A](https://codeforces.com/problemset/problem/106/A) | 1000 | implementation | 78 |
| [Palindromic Times](palindromic-times/main.tz) | [108/A](https://codeforces.com/problemset/problem/108/A) | 1000 | implementation, strings | 36 |
| [Lucky Sum of Digits](lucky-sum-of-digits/main.tz) | [109/A](https://codeforces.com/problemset/problem/109/A) | 1000 | brute force, implementation | 39 |
| [Cifera](cifera/main.tz) | [114/A](https://codeforces.com/problemset/problem/114/A) | 1000 | math | 64 |
| [String Task](string-task/program.tz) | [118/A](https://codeforces.com/problemset/problem/118/A) | 1000 | implementation | 42 |
| [Lucky Division](lucky-division/main.tz) | [122/A](https://codeforces.com/problemset/problem/122/A) | 1000 | brute force, number theory | 36 |
| [Lucky Substring](lucky-substring/main.tz) | [122/B](https://codeforces.com/problemset/problem/122/B) | 1000 | brute force, implementation | 42 |
| [The number of positions](the-number-of-positions/main.tz) | [124/A](https://codeforces.com/problemset/problem/124/A) | 1000 | math | 50 |
| [cAPS lOCK](caps-lock/main.tz) | [131/A](https://codeforces.com/problemset/problem/131/A) | 1000 | implementation, strings | 56 |
| [Petr and Book](petr-and-book/main.tz) | [139/A](https://codeforces.com/problemset/problem/139/A) | 1000 | implementation | 49 |
| [Help Vasilisa the Wise 2](help-vasilisa-the-wise-2/main.tz) | [143/A](https://codeforces.com/problemset/problem/143/A) | 1000 | brute force, math | 52 |
| [Rectangular Game](rectangular-game/main.tz) | [177/B1](https://codeforces.com/problemset/problem/177/B1) | 1000 | number theory | 26 |
| [Let's Watch Football](lets-watch-football/main.tz) | [195/A](https://codeforces.com/problemset/problem/195/A) | 1000 | binary search, brute force, math | 49 |
| [Little Elephant and Function](little-elephant-and-function/main.tz) | [221/A](https://codeforces.com/problemset/problem/221/A) | 1000 | implementation, math | 34 |
| [Little Elephant and Chess](little-elephant-and-chess/main.tz) | [259/A](https://codeforces.com/problemset/problem/259/A) | 1000 | brute force, strings | 33 |
| [Buttons](buttons/main.tz) | [268/B](https://codeforces.com/problemset/problem/268/B) | 1000 | implementation, math | 24 |
| [Dima and Friends](dima-and-friends/main.tz) | [272/A](https://codeforces.com/problemset/problem/272/A) | 1000 | implementation, math | 30 |
| [Vasily the Bear and Triangle](vasily-the-bear-and-triangle/main.tz) | [336/A](https://codeforces.com/problemset/problem/336/A) | 1000 | implementation, math | 30 |
| [Sereja and Coat Rack](sereja-and-coat-rack/main.tz) | [368/A](https://codeforces.com/problemset/problem/368/A) | 1000 | implementation | 35 |
| [K-Periodic Array](k-periodic-array/main.tz) | [371/A](https://codeforces.com/problemset/problem/371/A) | 1000 | greedy, implementation, math | 24 |
| [New Year Candles](new-year-candles/main.tz) | [379/A](https://codeforces.com/problemset/problem/379/A) | 1000 | implementation | 32 |
| [Bear and Raspberry](bear-and-raspberry/main.tz) | [385/A](https://codeforces.com/problemset/problem/385/A) | 1000 | brute force, greedy, implementation | 32 |
| [Fox and Number Game](fox-and-number-game/main.tz) | [389/A](https://codeforces.com/problemset/problem/389/A) | 1000 | greedy, math | 34 |
| [Queue on Bus Stop](queue-on-bus-stop/main.tz) | [435/A](https://codeforces.com/problemset/problem/435/A) | 1000 | implementation | 34 |
| [Jzzhu and Children](jzzhu-and-children/main.tz) | [450/A](https://codeforces.com/problemset/problem/450/A) | 1000 | implementation | 49 |
| [Eevee](eevee/main.tz) | [452/A](https://codeforces.com/problemset/problem/452/A) | 1000 | brute force, implementation, strings | 20 |
| [Dreamoon and Stairs](dreamoon-and-stairs/main.tz) | [476/A](https://codeforces.com/problemset/problem/476/A) | 1000 | implementation, math | 35 |
| [Expression](expression/main.tz) | [479/A](https://codeforces.com/problemset/problem/479/A) | 1000 | brute force, math | 29 |
| [Drazil and Date](drazil-and-date/main.tz) | [515/A](https://codeforces.com/problemset/problem/515/A) | 1000 | math | 40 |
| [Tavas and Nafas](tavas-and-nafas/main.tz) | [535/A](https://codeforces.com/problemset/problem/535/A) | 1000 | brute force, implementation | 100 |
| [Multiplication Table](multiplication-table-577-a/main.tz) | [577/A](https://codeforces.com/problemset/problem/577/A) | 1000 | implementation, number theory | 47 |
| [Raising Bacteria](raising-bacteria/main.tz) | [579/A](https://codeforces.com/problemset/problem/579/A) | 1000 | bitmasks | 36 |
| [Uncowed Forces](uncowed-forces/main.tz) | [604/A](https://codeforces.com/problemset/problem/604/A) | 1000 | implementation | 57 |
| [Pasha and Stick](pasha-and-stick/main.tz) | [610/A](https://codeforces.com/problemset/problem/610/A) | 1000 | combinatorics, math | 76 |
| [Infinite Sequence](infinite-sequence-622-a/main.tz) | [622/A](https://codeforces.com/problemset/problem/622/A) | 1000 | implementation, math | 37 |
| [Robot Sequence](robot-sequence/main.tz) | [626/A](https://codeforces.com/problemset/problem/626/A) | 1000 | brute force, implementation | 25 |
| [Tennis Tournament](tennis-tournament/main.tz) | [628/A](https://codeforces.com/problemset/problem/628/A) | 1000 | implementation, math | 38 |
| [Round House](round-house/main.tz) | [659/A](https://codeforces.com/problemset/problem/659/A) | 1000 | implementation, math | 50 |
| [Seating On Bus](seating-on-bus/main.tz) | [660/B](https://codeforces.com/problemset/problem/660/B) | 1000 | implementation | 23 |
| [Bear and Finding Criminals](bear-and-finding-criminals/main.tz) | [680/B](https://codeforces.com/problemset/problem/680/B) | 1000 | constructive algorithms, implementation | 24 |
| [Checking the Calendar](checking-the-calendar/main.tz) | [724/A](https://codeforces.com/problemset/problem/724/A) | 1000 | implementation | 68 |
| [Transformation: from A to B](transformation-from-a-to-b/main.tz) | [727/A](https://codeforces.com/problemset/problem/727/A) | 1000 | brute force, dfs and similar, math | 33 |
| [Grasshopper And the String](grasshopper-and-the-string/main.tz) | [733/A](https://codeforces.com/problemset/problem/733/A) | 1000 | implementation | 70 |
| [Arpa’s hard exam and Mehrdad’s naive cheat](arpas-hard-exam-and-mehrdads-naive-cheat/main.tz) | [742/A](https://codeforces.com/problemset/problem/742/A) | 1000 | implementation, math, number theory | 30 |
| [Dasha and Stairs](dasha-and-stairs/main.tz) | [761/A](https://codeforces.com/problemset/problem/761/A) | 1000 | brute force, constructive algorithms, implementation, math | 21 |
| [Shell Game](shell-game/main.tz) | [777/A](https://codeforces.com/problemset/problem/777/A) | 1000 | constructive algorithms, implementation, math | 68 |
| [Pupils Redistribution](pupils-redistribution/main.tz) | [779/A](https://codeforces.com/problemset/problem/779/A) | 1000 | constructive algorithms, math | 81 |
| [Mike and palindrome](mike-and-palindrome/main.tz) | [798/A](https://codeforces.com/problemset/problem/798/A) | 1000 | brute force, constructive algorithms, strings | 99 |
| [Find Amir](find-amir/main.tz) | [804/A](https://codeforces.com/problemset/problem/804/A) | 1000 | constructive algorithms, greedy, math | 31 |
| [Karen and Morning](karen-and-morning/main.tz) | [816/A](https://codeforces.com/problemset/problem/816/A) | 1000 | brute force, implementation | 160 |
| [Unimodal Array](unimodal-array/main.tz) | [831/A](https://codeforces.com/problemset/problem/831/A) | 1000 | implementation | 101 |
| [Weather Tomorrow](weather-tomorrow/main.tz) | [847/M](https://codeforces.com/problemset/problem/847/M) | 1000 | implementation, math | 26 |
| [Odds and Ends](odds-and-ends/main.tz) | [849/A](https://codeforces.com/problemset/problem/849/A) | 1000 | implementation | 74 |
| [Lazy Security Guard](lazy-security-guard/main.tz) | [859/B](https://codeforces.com/problemset/problem/859/B) | 1000 | brute force, geometry, math | 35 |
| [Mahmoud and Ehab and the MEX](mahmoud-and-ehab-and-the-mex/main.tz) | [862/A](https://codeforces.com/problemset/problem/862/A) | 1000 | greedy, implementation | 39 |
| [Polycarp and Letters](polycarp-and-letters/main.tz) | [864/B](https://codeforces.com/problemset/problem/864/B) | 1000 | brute force, implementation, strings | 72 |
| [ACM ICPC](acm-icpc/main.tz) | [886/A](https://codeforces.com/problemset/problem/886/A) | 1000 | brute force | 53 |
| [Div. 64](div-64/main.tz) | [887/A](https://codeforces.com/problemset/problem/887/A) | 1000 | implementation | 98 |
| [Buggy Robot](buggy-robot/main.tz) | [888/B](https://codeforces.com/problemset/problem/888/B) | 1000 | greedy | 25 |
| [Beautiful Divisors](beautiful-divisors/main.tz) | [893/B](https://codeforces.com/problemset/problem/893/B) | 1000 | brute force, implementation | 49 |
| [Generate Login](generate-login/main.tz) | [909/A](https://codeforces.com/problemset/problem/909/A) | 1000 | brute force, greedy, sortings | 64 |
| [Pizza, Pizza, Pizza!!!](pizza-pizza-pizza/main.tz) | [979/A](https://codeforces.com/problemset/problem/979/A) | 1000 | math | 47 |
| [Commentary Boxes](commentary-boxes/main.tz) | [990/A](https://codeforces.com/problemset/problem/990/A) | 1000 | implementation, math | 109 |
| [If at first you don't succeed...](if-at-first-you-dont-succeed/main.tz) | [991/A](https://codeforces.com/problemset/problem/991/A) | 1000 | implementation | 76 |
| [Pair of Toys](pair-of-toys/main.tz) | [1023/B](https://codeforces.com/problemset/problem/1023/B) | 1000 | math | 106 |
| [King Escape](king-escape/main.tz) | [1033/A](https://codeforces.com/problemset/problem/1033/A) | 1000 | dfs and similar, graphs, implementation | 42 |
| [Function Height](function-height/main.tz) | [1036/A](https://codeforces.com/problemset/problem/1036/A) | 1000 | math | 60 |
| [Palindrome Dance](palindrome-dance/main.tz) | [1040/A](https://codeforces.com/problemset/problem/1040/A) | 1000 | greedy | 53 |
| [Buying a TV Set](buying-a-tv-set/main.tz) | [1041/B](https://codeforces.com/problemset/problem/1041/B) | 1000 | math | 75 |
| [Disturbed People](disturbed-people/main.tz) | [1077/B](https://codeforces.com/problemset/problem/1077/B) | 1000 | greedy | 38 |
| [The Fair Nut and Elevator](the-fair-nut-and-elevator/main.tz) | [1084/A](https://codeforces.com/problemset/problem/1084/A) | 1000 | brute force, implementation | 33 |
| [Roman and Browser](roman-and-browser/main.tz) | [1100/A](https://codeforces.com/problemset/problem/1100/A) | 1000 | implementation | 85 |
| [Middle of the Contest](middle-of-the-contest/main.tz) | [1133/A](https://codeforces.com/problemset/problem/1133/A) | 1000 | implementation | 66 |
| [Nastya Is Playing Computer Games](nastya-is-playing-computer-games/main.tz) | [1136/B](https://codeforces.com/problemset/problem/1136/B) | 1000 | constructive algorithms, math | 79 |
| [Game 23](game-23/main.tz) | [1141/A](https://codeforces.com/problemset/problem/1141/A) | 1000 | implementation, math | 77 |
| [Maxim and Biology](maxim-and-biology/main.tz) | [1151/A](https://codeforces.com/problemset/problem/1151/A) | 1000 | brute force, strings | 36 |
| [Digits Sequence (Easy Edition)](digits-sequence-easy-edition/main.tz) | [1177/A](https://codeforces.com/problemset/problem/1177/A) | 1000 | implementation | 81 |
| [Chunga-Changa](chunga-changa/main.tz) | [1181/A](https://codeforces.com/problemset/problem/1181/A) | 1000 | greedy, math | 39 |
| [Filling Shapes](filling-shapes/main.tz) | [1182/A](https://codeforces.com/problemset/problem/1182/A) | 1000 | dp, math | 22 |
| [Sport Mafia](sport-mafia/main.tz) | [1195/B](https://codeforces.com/problemset/problem/1195/B) | 1000 | binary search, brute force, math | 53 |
| [BowWow and the Timetable](bowwow-and-the-timetable/main.tz) | [1204/A](https://codeforces.com/problemset/problem/1204/A) | 1000 | math | 50 |
| [Yellow Cards](yellow-cards/main.tz) | [1215/A](https://codeforces.com/problemset/problem/1215/A) | 1000 | greedy, implementation, math | 44 |
| [TV Subscriptions (Easy Version)](tv-subscriptions-easy-version/main.tz) | [1225/B1](https://codeforces.com/problemset/problem/1225/B1) | 1000 | implementation | 26 |
| [Копирование файлов I](i-1769-b1/main.tz) | [1769/B1](https://codeforces.com/problemset/problem/1769/B1) | 1000 | *special, brute force, implementation, math | 38 |
| [Easy As ABC](easy-as-abc/main.tz) | [1906/A](https://codeforces.com/problemset/problem/1906/A) | 1000 | brute force | 55 |
| [Correct Solution?](correct-solution/main.tz) | [12/B](https://codeforces.com/problemset/problem/12/B) | 1100 | implementation, sortings | 32 |
| [Cubical Planet](cubical-planet/main.tz) | [39/D](https://codeforces.com/problemset/problem/39/D) | 1100 | math | 59 |
| [Letter](letter/main.tz) | [43/B](https://codeforces.com/problemset/problem/43/B) | 1100 | implementation, strings | 30 |
| [Irrational problem](irrational-problem/main.tz) | [68/A](https://codeforces.com/problemset/problem/68/A) | 1100 | implementation, number theory | 41 |
| [Double Cola](double-cola/main.tz) | [82/A](https://codeforces.com/problemset/problem/82/A) | 1100 | implementation, math | 41 |
| [Lucky String](lucky-string/main.tz) | [110/B](https://codeforces.com/problemset/problem/110/B) | 1100 | constructive algorithms, strings | 27 |
| [Little Pigs and Wolves](little-pigs-and-wolves/main.tz) | [116/B](https://codeforces.com/problemset/problem/116/B) | 1100 | greedy, implementation | 76 |
| [Lucky Sum](lucky-sum/main.tz) | [121/A](https://codeforces.com/problemset/problem/121/A) | 1100 | implementation | 42 |
| [Ternary Logic](ternary-logic/main.tz) | [136/B](https://codeforces.com/problemset/problem/136/B) | 1100 | implementation, math | 101 |
| [Unlucky Ticket](unlucky-ticket/main.tz) | [160/B](https://codeforces.com/problemset/problem/160/B) | 1100 | greedy, sortings | 55 |
| [Rank List](rank-list/main.tz) | [166/A](https://codeforces.com/problemset/problem/166/A) | 1100 | binary search, implementation, sortings | 46 |
| [Vasya and the Bus](vasya-and-the-bus/main.tz) | [190/A](https://codeforces.com/problemset/problem/190/A) | 1100 | greedy, math | 54 |
| [Parallelepiped](parallelepiped/main.tz) | [224/A](https://codeforces.com/problemset/problem/224/A) | 1100 | brute force, geometry, math | 27 |
| [Heads or Tails](heads-or-tails/main.tz) | [242/A](https://codeforces.com/problemset/problem/242/A) | 1100 | brute force, implementation | 18 |
| [Sockets](sockets/main.tz) | [257/A](https://codeforces.com/problemset/problem/257/A) | 1100 | greedy, implementation, sortings | 34 |
| [Little Elephant and Magic Square](little-elephant-and-magic-square/main.tz) | [259/B](https://codeforces.com/problemset/problem/259/B) | 1100 | brute force, implementation | 24 |
| [IQ Test](iq-test-287-a/main.tz) | [287/A](https://codeforces.com/problemset/problem/287/A) | 1100 | brute force, implementation | 30 |
| [Special Task](special-task/main.tz) | [316/A1](https://codeforces.com/problemset/problem/316/A1) | 1100 | greedy | 40 |
| [Rook, Bishop and King](rook-bishop-and-king/main.tz) | [370/A](https://codeforces.com/problemset/problem/370/A) | 1100 | graphs, math, shortest paths | 42 |
| [Nuts](nuts/main.tz) | [402/A](https://codeforces.com/problemset/problem/402/A) | 1100 | greedy, math | 36 |
| [Kitahara Haruki's Gift](kitahara-harukis-gift/main.tz) | [433/A](https://codeforces.com/problemset/problem/433/A) | 1100 | brute force, implementation | 50 |
| [MUH and Sticks](muh-and-sticks/main.tz) | [471/A](https://codeforces.com/problemset/problem/471/A) | 1100 | implementation | 29 |
| [Bayan Bus](bayan-bus/main.tz) | [475/A](https://codeforces.com/problemset/problem/475/A) | 1100 | implementation | 35 |
| [Initial Bet](initial-bet/main.tz) | [478/A](https://codeforces.com/problemset/problem/478/A) | 1100 | implementation | 19 |
| [Giga Tower](giga-tower/main.tz) | [488/A](https://codeforces.com/problemset/problem/488/A) | 1100 | brute force | 35 |
| [Digital Counter](digital-counter/main.tz) | [495/A](https://codeforces.com/problemset/problem/495/A) | 1100 | implementation | 29 |
| [Playing with Paper](playing-with-paper/main.tz) | [527/A](https://codeforces.com/problemset/problem/527/A) | 1100 | implementation, math | 46 |
| [Tavas and SaDDas](tavas-and-saddas/main.tz) | [535/B](https://codeforces.com/problemset/problem/535/B) | 1100 | bitmasks, brute force, combinatorics, implementation | 33 |
| [Set of Strings](set-of-strings/main.tz) | [544/A](https://codeforces.com/problemset/problem/544/A) | 1100 | implementation, strings | 33 |
| [Ilya and Diplomas](ilya-and-diplomas/main.tz) | [557/A](https://codeforces.com/problemset/problem/557/A) | 1100 | greedy, implementation, math | 56 |
| [The Monster and the Squirrel](the-monster-and-the-squirrel/main.tz) | [592/B](https://codeforces.com/problemset/problem/592/B) | 1100 | math | 24 |
| [Wilbur and Swimming Pool](wilbur-and-swimming-pool/main.tz) | [596/A](https://codeforces.com/problemset/problem/596/A) | 1100 | geometry, implementation | 121 |
| [Two Bases](two-bases/main.tz) | [602/A](https://codeforces.com/problemset/problem/602/A) | 1100 | brute force, implementation | 118 |
| [Making a String](making-a-string/main.tz) | [624/B](https://codeforces.com/problemset/problem/624/B) | 1100 | greedy, sortings | 57 |
| [Ebony and Ivory](ebony-and-ivory/main.tz) | [633/A](https://codeforces.com/problemset/problem/633/A) | 1100 | brute force, math, number theory | 134 |
| [Orchestra](orchestra/main.tz) | [635/A](https://codeforces.com/problemset/problem/635/A) | 1100 | brute force, implementation | 22 |
| [Home Numbers](home-numbers/main.tz) | [638/A](https://codeforces.com/problemset/problem/638/A) | 1100 | *special, constructive algorithms, math | 69 |
| [Joysticks](joysticks/main.tz) | [651/A](https://codeforces.com/problemset/problem/651/A) | 1100 | dp, greedy, implementation, math | 39 |
| [Infinite Sequence](infinite-sequence/main.tz) | [675/A](https://codeforces.com/problemset/problem/675/A) | 1100 | math | 178 |
| [Alyona and Numbers](alyona-and-numbers/main.tz) | [682/A](https://codeforces.com/problemset/problem/682/A) | 1100 | constructive algorithms, math, number theory | 128 |
| [Collective Mindsets (easy)](collective-mindsets-easy/main.tz) | [690/A1](https://codeforces.com/problemset/problem/690/A1) | 1100 | - | 30 |
| [Meeting of Old Friends](meeting-of-old-friends/main.tz) | [714/A](https://codeforces.com/problemset/problem/714/A) | 1100 | implementation, math | 96 |
| [Vitya in the Countryside](vitya-in-the-countryside/main.tz) | [719/A](https://codeforces.com/problemset/problem/719/A) | 1100 | implementation | 56 |
| [Text Document Analysis](text-document-analysis/main.tz) | [723/B](https://codeforces.com/problemset/problem/723/B) | 1100 | expression parsing, implementation, strings | 41 |
| [Ilya and tic-tac-toe game](ilya-and-tic-tac-toe-game/main.tz) | [754/B](https://codeforces.com/problemset/problem/754/B) | 1100 | brute force, implementation | 95 |
| [Blown Garland](blown-garland/main.tz) | [758/B](https://codeforces.com/problemset/problem/758/B) | 1100 | brute force, implementation, number theory | 65 |
| [Code obfuscation](code-obfuscation/main.tz) | [765/B](https://codeforces.com/problemset/problem/765/B) | 1100 | greedy, implementation, strings | 59 |
| [Weird Rounding](weird-rounding/main.tz) | [779/B](https://codeforces.com/problemset/problem/779/B) | 1100 | brute force, greedy | 161 |
| [Carrot Cakes](carrot-cakes/main.tz) | [799/A](https://codeforces.com/problemset/problem/799/A) | 1100 | brute force, implementation | 93 |
| [Vicious Keyboard](vicious-keyboard/main.tz) | [801/A](https://codeforces.com/problemset/problem/801/A) | 1100 | brute force | 63 |
| [k-rounding](k-rounding/main.tz) | [858/A](https://codeforces.com/problemset/problem/858/A) | 1100 | brute force, math, number theory | 96 |
| [The Eternal Immortality](the-eternal-immortality/main.tz) | [869/B](https://codeforces.com/problemset/problem/869/B) | 1100 | math | 63 |
| [Alex and broken contest](alex-and-broken-contest/main.tz) | [877/A](https://codeforces.com/problemset/problem/877/A) | 1100 | implementation, strings | 55 |
| [Quadcopter Competition](quadcopter-competition/main.tz) | [883/M](https://codeforces.com/problemset/problem/883/M) | 1100 | greedy, math | 100 |
| [Perfect Number](perfect-number/main.tz) | [919/B](https://codeforces.com/problemset/problem/919/B) | 1100 | binary search, brute force, dp, implementation, number theory | 35 |
| [Weird Subtraction Process](weird-subtraction-process/main.tz) | [946/B](https://codeforces.com/problemset/problem/946/B) | 1100 | math, number theory | 81 |
| [Mancala](mancala/main.tz) | [975/B](https://codeforces.com/problemset/problem/975/B) | 1100 | brute force, implementation | 26 |
| [Chess Placing](chess-placing/main.tz) | [985/A](https://codeforces.com/problemset/problem/985/A) | 1100 | implementation | 27 |
| [High School: Become Human](high-school-become-human/main.tz) | [987/B](https://codeforces.com/problemset/problem/987/B) | 1100 | math | 48 |
| [Square Difference](square-difference/main.tz) | [1033/B](https://codeforces.com/problemset/problem/1033/B) | 1100 | math, number theory | 59 |
| [Benches](benches/main.tz) | [1042/A](https://codeforces.com/problemset/problem/1042/A) | 1100 | binary search, implementation | 65 |
| [Maximum Sum of Digits](maximum-sum-of-digits/main.tz) | [1060/B](https://codeforces.com/problemset/problem/1060/B) | 1100 | greedy | 68 |
| [Div Times Mod](div-times-mod/main.tz) | [1085/B](https://codeforces.com/problemset/problem/1085/B) | 1100 | math | 28 |
| [Squares and Segments](squares-and-segments/main.tz) | [1099/B](https://codeforces.com/problemset/problem/1099/B) | 1100 | binary search, constructive algorithms, math | 63 |
| [Regular Bracket Sequence](regular-bracket-sequence/main.tz) | [1132/A](https://codeforces.com/problemset/problem/1132/A) | 1100 | greedy, implementation | 173 |
| [Reachable Numbers](reachable-numbers/main.tz) | [1157/A](https://codeforces.com/problemset/problem/1157/A) | 1100 | implementation | 130 |
| [Badges](badges/main.tz) | [1214/B](https://codeforces.com/problemset/problem/1214/B) | 1100 | brute force, math | 35 |
| [Hexadecimal's Numbers](hexadecimals-numbers/main.tz) | [9/C](https://codeforces.com/problemset/problem/9/C) | 1200 | brute force, implementation, math | 36 |
| [You're Given a String...](youre-given-a-string/main.tz) | [23/A](https://codeforces.com/problemset/problem/23/A) | 1200 | brute force, greedy | 45 |
| [Chess](chess/main.tz) | [38/B](https://codeforces.com/problemset/problem/38/B) | 1200 | brute force, implementation, math | 40 |
| [Coins](coins-47-b/main.tz) | [47/B](https://codeforces.com/problemset/problem/47/B) | 1200 | implementation | 50 |
| [Little Frog](little-frog/main.tz) | [53/C](https://codeforces.com/problemset/problem/53/C) | 1200 | constructive algorithms | 10 |
| [Flea travel](flea-travel/main.tz) | [55/A](https://codeforces.com/problemset/problem/55/A) | 1200 | implementation, math | 83 |
| [Fortune Telling](fortune-telling/main.tz) | [59/B](https://codeforces.com/problemset/problem/59/B) | 1200 | implementation, number theory | 43 |
| [Bus Game](bus-game/main.tz) | [79/A](https://codeforces.com/problemset/problem/79/A) | 1200 | greedy | 99 |
| [Chord](chord/main.tz) | [88/A](https://codeforces.com/problemset/problem/88/A) | 1200 | brute force, implementation | 75 |
| [Petya and Square](petya-and-square/main.tz) | [112/B](https://codeforces.com/problemset/problem/112/B) | 1200 | implementation, math | 33 |
| [Unary](unary/main.tz) | [133/B](https://codeforces.com/problemset/problem/133/B) | 1200 | implementation | 67 |
| [Mysterious numbers - 1](mysterious-numbers-1/main.tz) | [171/A](https://codeforces.com/problemset/problem/171/A) | 1200 | *special, constructive algorithms | 41 |
| [Pseudorandom Sequence Period](pseudorandom-sequence-period/main.tz) | [172/B](https://codeforces.com/problemset/problem/172/B) | 1200 | *special, implementation, number theory | 56 |
| [Two Problems](two-problems/main.tz) | [203/A](https://codeforces.com/problemset/problem/203/A) | 1200 | brute force, implementation | 51 |
| [Tiling with Hexagons](tiling-with-hexagons/main.tz) | [216/A](https://codeforces.com/problemset/problem/216/A) | 1200 | implementation, math | 40 |
| [Two Bags of Potatoes](two-bags-of-potatoes/main.tz) | [239/A](https://codeforces.com/problemset/problem/239/A) | 1200 | greedy, implementation, math | 40 |
| [Pythagorean Theorem II](pythagorean-theorem-ii/main.tz) | [304/A](https://codeforces.com/problemset/problem/304/A) | 1200 | brute force, math | 32 |
| [Flipping Game](flipping-game/main.tz) | [327/A](https://codeforces.com/problemset/problem/327/A) | 1200 | brute force, dp, implementation | 21 |
| [The Wall](the-wall/main.tz) | [340/A](https://codeforces.com/problemset/problem/340/A) | 1200 | math | 35 |
| [Simple Molecules](simple-molecules/main.tz) | [344/B](https://codeforces.com/problemset/problem/344/B) | 1200 | brute force, graphs, math | 32 |
| [Domino](domino/main.tz) | [353/A](https://codeforces.com/problemset/problem/353/A) | 1200 | implementation, math | 59 |
| [Data Recovery](data-recovery/main.tz) | [413/A](https://codeforces.com/problemset/problem/413/A) | 1200 | implementation | 68 |
| [Shower Line](shower-line/main.tz) | [431/B](https://codeforces.com/problemset/problem/431/B) | 1200 | brute force, implementation | 31 |
| [Cheap Travel](cheap-travel/main.tz) | [466/A](https://codeforces.com/problemset/problem/466/A) | 1200 | implementation | 19 |
| [Chewbaсca and Number](chewbaca-and-number/main.tz) | [514/A](https://codeforces.com/problemset/problem/514/A) | 1200 | greedy, implementation | 43 |
| [Vanya and Books](vanya-and-books/main.tz) | [552/B](https://codeforces.com/problemset/problem/552/B) | 1200 | implementation, math | 55 |
| [Gerald is into Art](gerald-is-into-art/main.tz) | [560/B](https://codeforces.com/problemset/problem/560/B) | 1200 | constructive algorithms, implementation | 101 |
| [Bear and Elections](bear-and-elections/main.tz) | [574/A](https://codeforces.com/problemset/problem/574/A) | 1200 | greedy, implementation | 35 |
| [PawnChess](pawnchess/main.tz) | [592/A](https://codeforces.com/problemset/problem/592/A) | 1200 | implementation | 56 |
| [Magic Spheres](magic-spheres/main.tz) | [606/A](https://codeforces.com/problemset/problem/606/A) | 1200 | implementation | 79 |
| [Amity Assessment](amity-assessment/main.tz) | [645/A](https://codeforces.com/problemset/problem/645/A) | 1200 | brute force, constructive algorithms, implementation | 102 |
| [Mischievous Mess Makers](mischievous-mess-makers/main.tz) | [645/B](https://codeforces.com/problemset/problem/645/B) | 1200 | greedy, math | 92 |
| [The Check of the Point](the-check-of-the-point/main.tz) | [683/A](https://codeforces.com/problemset/problem/683/A) | 1200 | *special, geometry | 70 |
| [Food on the Plane](food-on-the-plane/main.tz) | [725/B](https://codeforces.com/problemset/problem/725/B) | 1200 | implementation, math | 119 |
| [Sanatorium](sanatorium/main.tz) | [732/C](https://codeforces.com/problemset/problem/732/C) | 1200 | binary search, constructive algorithms, greedy, implementation, math | 83 |
| [Chloe and the sequence](chloe-and-the-sequence/main.tz) | [743/B](https://codeforces.com/problemset/problem/743/B) | 1200 | binary search, bitmasks, constructive algorithms, implementation | 39 |
| [Table Tennis Game 2](table-tennis-game-2/main.tz) | [765/C](https://codeforces.com/problemset/problem/765/C) | 1200 | math | 279 |
| [Maximum Number](maximum-number/main.tz) | [774/C](https://codeforces.com/problemset/problem/774/C) | 1200 | *special, constructive algorithms, greedy, implementation | 13 |
| [Sherlock and his girlfriend](sherlock-and-his-girlfriend/main.tz) | [776/B](https://codeforces.com/problemset/problem/776/B) | 1200 | constructive algorithms, number theory | 27 |
| [The Monster](the-monster/main.tz) | [787/A](https://codeforces.com/problemset/problem/787/A) | 1200 | brute force, math, number theory | 58 |
| [Sagheer and Crossroads](sagheer-and-crossroads/main.tz) | [812/A](https://codeforces.com/problemset/problem/812/A) | 1200 | implementation | 93 |
| [Treasure Hunt](treasure-hunt/main.tz) | [817/A](https://codeforces.com/problemset/problem/817/A) | 1200 | implementation, math, number theory | 61 |
| [Maxim Buys an Apartment](maxim-buys-an-apartment/main.tz) | [854/B](https://codeforces.com/problemset/problem/854/B) | 1200 | constructive algorithms, math | 63 |
| [Classroom Watch](classroom-watch/main.tz) | [875/A](https://codeforces.com/problemset/problem/875/A) | 1200 | brute force, math | 18 |
| [Months and Years](months-and-years/main.tz) | [899/B](https://codeforces.com/problemset/problem/899/B) | 1200 | implementation | 62 |
| [Two Cakes](two-cakes/main.tz) | [911/B](https://codeforces.com/problemset/problem/911/B) | 1200 | binary search, brute force, implementation | 135 |
| [World Cup](world-cup/main.tz) | [931/B](https://codeforces.com/problemset/problem/931/B) | 1200 | constructive algorithms, implementation | 64 |
| [Points on the line](points-on-the-line/main.tz) | [940/A](https://codeforces.com/problemset/problem/940/A) | 1200 | brute force, greedy, sortings | 35 |
| [Cutting](cutting/main.tz) | [998/B](https://codeforces.com/problemset/problem/998/B) | 1200 | dp, greedy, sortings | 34 |
| [Planning The Expedition](planning-the-expedition/main.tz) | [1011/B](https://codeforces.com/problemset/problem/1011/B) | 1200 | binary search, brute force, implementation | 31 |
| [Obtaining the String](obtaining-the-string/main.tz) | [1015/B](https://codeforces.com/problemset/problem/1015/B) | 1200 | implementation | 48 |
| [LCM](lcm/main.tz) | [1068/B](https://codeforces.com/problemset/problem/1068/B) | 1200 | math, number theory | 52 |
| [Petr and a Combination Lock](petr-and-a-combination-lock/main.tz) | [1097/B](https://codeforces.com/problemset/problem/1097/B) | 1200 | bitmasks, brute force, dp | 46 |
| [Minimum Triangulation](minimum-triangulation/main.tz) | [1140/D](https://codeforces.com/problemset/problem/1140/D) | 1200 | dp, greedy, math | 55 |
| [Nirvana](nirvana/main.tz) | [1143/B](https://codeforces.com/problemset/problem/1143/B) | 1200 | brute force, math, number theory | 47 |
| [Make Them Equal](make-them-equal/main.tz) | [1154/B](https://codeforces.com/problemset/problem/1154/B) | 1200 | math | 155 |
| [Heidi Learns Hashing (Easy)](heidi-learns-hashing-easy/main.tz) | [1184/A1](https://codeforces.com/problemset/problem/1184/A1) | 1200 | brute force, math, number theory | 49 |
| [Exam in BerSU (easy version)](exam-in-bersu-easy-version/main.tz) | [1185/C1](https://codeforces.com/problemset/problem/1185/C1) | 1200 | greedy, sortings | 39 |
| [Tokitsukaze and Mahjong](tokitsukaze-and-mahjong/main.tz) | [1191/B](https://codeforces.com/problemset/problem/1191/B) | 1200 | brute force, implementation | 213 |
| [Another Permutation Problem](another-permutation-problem/main.tz) | [1859/C](https://codeforces.com/problemset/problem/1859/C) | 1200 | brute force, dp, greedy, math | 15 |
| [IQ test](iq-test/main.tz) | [25/A](https://codeforces.com/problemset/problem/25/A) | 1300 | brute force | 32 |
| [Page Numbers](page-numbers/main.tz) | [34/C](https://codeforces.com/problemset/problem/34/C) | 1300 | expression parsing, implementation, sortings, strings | 26 |
| [Find Color](find-color/main.tz) | [40/A](https://codeforces.com/problemset/problem/40/A) | 1300 | constructive algorithms, geometry, implementation, math | 70 |
| [Email address](email-address/main.tz) | [41/C](https://codeforces.com/problemset/problem/41/C) | 1300 | expression parsing, implementation | 52 |
| [Square Earth?](square-earth/main.tz) | [57/A](https://codeforces.com/problemset/problem/57/A) | 1300 | dfs and similar, greedy, implementation | 55 |
| [Coins](coins-58-b/main.tz) | [58/B](https://codeforces.com/problemset/problem/58/B) | 1300 | greedy | 50 |
| [A Student's Dream](a-students-dream/main.tz) | [62/A](https://codeforces.com/problemset/problem/62/A) | 1300 | greedy, math | 60 |
| [Petya and Java](petya-and-java/main.tz) | [66/A](https://codeforces.com/problemset/problem/66/A) | 1300 | implementation, strings | 90 |
| [Cookies](cookies/main.tz) | [70/A](https://codeforces.com/problemset/problem/70/A) | 1300 | math | 25 |
| [Progress Bar](progress-bar/main.tz) | [71/B](https://codeforces.com/problemset/problem/71/B) | 1300 | implementation, math | 50 |
| [Friends](friends/main.tz) | [94/B](https://codeforces.com/problemset/problem/94/B) | 1300 | graphs, implementation, math | 85 |
| [Lucky Numbers (easy)](lucky-numbers-easy/main.tz) | [96/B](https://codeforces.com/problemset/problem/96/B) | 1300 | binary search, bitmasks, brute force | 55 |
| [Lucky Mask](lucky-mask/main.tz) | [146/B](https://codeforces.com/problemset/problem/146/B) | 1300 | brute force, implementation | 43 |
| [Star](star/main.tz) | [171/B](https://codeforces.com/problemset/problem/171/B) | 1300 | *special, combinatorics | 40 |
| [Plant](plant/main.tz) | [185/A](https://codeforces.com/problemset/problem/185/A) | 1300 | math | 49 |
| [Cut Ribbon](cut-ribbon/main.tz) | [189/A](https://codeforces.com/problemset/problem/189/A) | 1300 | brute force, dp | 58 |
| [Counting Rhombi](counting-rhombi/main.tz) | [189/B](https://codeforces.com/problemset/problem/189/B) | 1300 | brute force, math | 26 |
| [Funky Numbers](funky-numbers/main.tz) | [192/A](https://codeforces.com/problemset/problem/192/A) | 1300 | binary search, brute force, implementation | 71 |
| [After Training](after-training/main.tz) | [195/B](https://codeforces.com/problemset/problem/195/B) | 1300 | data structures, implementation, math | 29 |
| [Little Elephant and Numbers](little-elephant-and-numbers/main.tz) | [221/B](https://codeforces.com/problemset/problem/221/B) | 1300 | implementation | 39 |
| [Where do I Turn?](where-do-i-turn/main.tz) | [227/A](https://codeforces.com/problemset/problem/227/A) | 1300 | geometry | 48 |
| [Easy Number Challenge](easy-number-challenge/main.tz) | [236/B](https://codeforces.com/problemset/problem/236/B) | 1300 | implementation, number theory | 102 |
| [Not Wool Sequences](not-wool-sequences/main.tz) | [238/A](https://codeforces.com/problemset/problem/238/A) | 1300 | constructive algorithms, math | 43 |
| [Playing Cubes](playing-cubes/main.tz) | [257/B](https://codeforces.com/problemset/problem/257/B) | 1300 | games, greedy, implementation | 40 |
| [Polo the Penguin and Strings](polo-the-penguin-and-strings/main.tz) | [288/A](https://codeforces.com/problemset/problem/288/A) | 1300 | greedy | 24 |
| [Calendar](calendar/main.tz) | [304/B](https://codeforces.com/problemset/problem/304/B) | 1300 | brute force, implementation | 40 |
| [Difference Row](difference-row/main.tz) | [347/A](https://codeforces.com/problemset/problem/347/A) | 1300 | constructive algorithms, implementation, sortings | 16 |
| [Fox Dividing Cheese](fox-dividing-cheese/main.tz) | [371/B](https://codeforces.com/problemset/problem/371/B) | 1300 | math, number theory | 54 |
| [The Child and Homework](the-child-and-homework/main.tz) | [437/A](https://codeforces.com/problemset/problem/437/A) | 1300 | implementation | 35 |
| [Jzzhu and Sequences](jzzhu-and-sequences/main.tz) | [450/B](https://codeforces.com/problemset/problem/450/B) | 1300 | implementation, math | 74 |
| [Random Teams](random-teams/main.tz) | [478/B](https://codeforces.com/problemset/problem/478/B) | 1300 | combinatorics, constructive algorithms, greedy, math | 26 |
| [A and B and Team Training](team-training/program.tz) | [519/C](https://codeforces.com/problemset/problem/519/C) | 1300 | greedy | 52 |
| [King of Thieves](king-of-thieves/main.tz) | [526/A](https://codeforces.com/problemset/problem/526/A) | 1300 | brute force, implementation | 65 |
| [Simple Game](simple-game/main.tz) | [570/B](https://codeforces.com/problemset/problem/570/B) | 1300 | constructive algorithms, games, greedy, implementation, math | 60 |
| [Duff in Love](duff-in-love/main.tz) | [588/B](https://codeforces.com/problemset/problem/588/B) | 1300 | math | 53 |
| [New Year and Old Property](new-year-and-old-property/main.tz) | [611/B](https://codeforces.com/problemset/problem/611/B) | 1300 | bitmasks, brute force, implementation | 103 |
| [Chocolate](chocolate/main.tz) | [617/B](https://codeforces.com/problemset/problem/617/B) | 1300 | combinatorics | 26 |
| [Cards](cards/main.tz) | [626/B](https://codeforces.com/problemset/problem/626/B) | 1300 | constructive algorithms, dp, math | 46 |
| [A Trivial Problem](a-trivial-problem/main.tz) | [633/B](https://codeforces.com/problemset/problem/633/B) | 1300 | brute force, constructive algorithms, math, number theory | 68 |
| [Bear and Compressing](bear-and-compressing/program.tz) | [653/B](https://codeforces.com/problemset/problem/653/B) | 1300 | strings | 32 |
| [Economy Game](economy-game/main.tz) | [681/B](https://codeforces.com/problemset/problem/681/B) | 1300 | brute force | 63 |
| [Alyona and copybooks](alyona-and-copybooks/main.tz) | [740/A](https://codeforces.com/problemset/problem/740/A) | 1300 | brute force, implementation | 89 |
| [Dasha and friends](dasha-and-friends/main.tz) | [761/B](https://codeforces.com/problemset/problem/761/B) | 1300 | brute force, implementation, math | 134 |
| [Maximize Sum of Digits](maximize-sum-of-digits/main.tz) | [770/B](https://codeforces.com/problemset/problem/770/B) | 1300 | *special, implementation, math | 278 |
| [T-Shirt Hunt](t-shirt-hunt/main.tz) | [807/B](https://codeforces.com/problemset/problem/807/B) | 1300 | brute force, implementation | 48 |
| [Okabe and Banana Trees](okabe-and-banana-trees/main.tz) | [821/B](https://codeforces.com/problemset/problem/821/B) | 1300 | brute force, math | 38 |
| [Cubes for Masha](cubes-for-masha/main.tz) | [887/B](https://codeforces.com/problemset/problem/887/B) | 1300 | brute force, implementation | 96 |
| [Chtholly's request](chthollys-request/main.tz) | [897/B](https://codeforces.com/problemset/problem/897/B) | 1300 | brute force | 26 |
| [Position in Fraction](position-in-fraction/main.tz) | [900/B](https://codeforces.com/problemset/problem/900/B) | 1300 | math, number theory | 33 |
| [Segments](segments/main.tz) | [909/B](https://codeforces.com/problemset/problem/909/B) | 1300 | constructive algorithms, math | 102 |
| [New Year's Eve](new-years-eve/main.tz) | [912/B](https://codeforces.com/problemset/problem/912/B) | 1300 | bitmasks, constructive algorithms, number theory | 58 |
| [Browser](browser/main.tz) | [915/B](https://codeforces.com/problemset/problem/915/B) | 1300 | implementation | 229 |
| [Cloning Toys](cloning-toys/main.tz) | [922/A](https://codeforces.com/problemset/problem/922/A) | 1300 | implementation | 52 |
| [Magic Forest](magic-forest/main.tz) | [922/B](https://codeforces.com/problemset/problem/922/B) | 1300 | brute force | 44 |
| [2-3-numbers](2-3-numbers/main.tz) | [926/A](https://codeforces.com/problemset/problem/926/A) | 1300 | implementation, math | 53 |
| [Tritonic Iridescence](tritonic-iridescence/main.tz) | [957/A](https://codeforces.com/problemset/problem/957/A) | 1300 | implementation | 45 |
| [Lara Croft and the New Game](lara-croft-and-the-new-game/main.tz) | [976/B](https://codeforces.com/problemset/problem/976/B) | 1300 | implementation, math | 84 |
| [Many Equal Substrings](many-equal-substrings/main.tz) | [1029/A](https://codeforces.com/problemset/problem/1029/A) | 1300 | implementation, strings | 78 |
| [Vasya and Golden Ticket](vasya-and-golden-ticket/main.tz) | [1030/C](https://codeforces.com/problemset/problem/1030/C) | 1300 | implementation | 86 |
| [Packets](packets/main.tz) | [1037/A](https://codeforces.com/problemset/problem/1037/A) | 1300 | constructive algorithms, greedy, math | 36 |
| [A Prank](a-prank/main.tz) | [1062/A](https://codeforces.com/problemset/problem/1062/A) | 1300 | greedy, implementation | 99 |
| [Vasya and Isolated Vertices](vasya-and-isolated-vertices/main.tz) | [1065/B](https://codeforces.com/problemset/problem/1065/B) | 1300 | constructive algorithms, graphs | 23 |
| [Tiles](tiles/main.tz) | [1178/C](https://codeforces.com/problemset/problem/1178/C) | 1300 | combinatorics, greedy, math | 18 |
| [Move and Turn](move-and-turn/main.tz) | [1459/B](https://codeforces.com/problemset/problem/1459/B) | 1300 | dp, math | 18 |
| [Permutations](permutations/main.tz) | [124/B](https://codeforces.com/problemset/problem/124/B) | 1400 | brute force, combinatorics, implementation | 128 |
| [Measuring Lengths in Baden](measuring-lengths-in-baden/main.tz) | [125/A](https://codeforces.com/problemset/problem/125/A) | 1400 | math | 22 |
| [The World is a Theatre](the-world-is-a-theatre/main.tz) | [131/C](https://codeforces.com/problemset/problem/131/C) | 1400 | combinatorics, math | 39 |
| [Hopscotch](hopscotch/main.tz) | [141/B](https://codeforces.com/problemset/problem/141/B) | 1400 | geometry, math | 148 |
| [Robot Bicorn Attack](robot-bicorn-attack/main.tz) | [175/A](https://codeforces.com/problemset/problem/175/A) | 1400 | brute force, implementation | 134 |
| [Special Offer! Super Price 999 Bourles!](special-offer-super-price-999-bourles/main.tz) | [219/B](https://codeforces.com/problemset/problem/219/B) | 1400 | implementation | 102 |
| [Flying Saucer Segments](flying-saucer-segments/main.tz) | [226/A](https://codeforces.com/problemset/problem/226/A) | 1400 | math | 78 |
| [Non-square Equation](non-square-equation/main.tz) | [233/B](https://codeforces.com/problemset/problem/233/B) | 1400 | binary search, brute force, math | 48 |
| [Chilly Willy](chilly-willy/main.tz) | [248/B](https://codeforces.com/problemset/problem/248/B) | 1400 | math, number theory | 41 |
| [Point on Spiral](point-on-spiral/main.tz) | [279/A](https://codeforces.com/problemset/problem/279/A) | 1400 | brute force, geometry, implementation | 32 |
| [Cows and Primitive Roots](cows-and-primitive-roots/main.tz) | [284/A](https://codeforces.com/problemset/problem/284/A) | 1400 | implementation, math, number theory | 36 |
| [Lucky Permutation](lucky-permutation/main.tz) | [286/A](https://codeforces.com/problemset/problem/286/A) | 1400 | constructive algorithms, math | 21 |
| [Mysterious strings](mysterious-strings/main.tz) | [290/A](https://codeforces.com/problemset/problem/290/A) | 1400 | *special, implementation | 40 |
| [Orange](orange/main.tz) | [290/D](https://codeforces.com/problemset/problem/290/D) | 1400 | *special, implementation | 44 |
| [Eight Point Sets](eight-point-sets/main.tz) | [334/B](https://codeforces.com/problemset/problem/334/B) | 1400 | sortings | 45 |
| [Routine Problem](routine-problem/main.tz) | [337/B](https://codeforces.com/problemset/problem/337/B) | 1400 | greedy, math, number theory | 34 |
| [Fly, freebies, fly!](fly-freebies-fly/main.tz) | [386/B](https://codeforces.com/problemset/problem/386/B) | 1400 | binary search, brute force, implementation | 30 |
| [Fox and Box Accumulation](fox-and-box-accumulation/main.tz) | [388/A](https://codeforces.com/problemset/problem/388/A) | 1400 | greedy, sortings | 36 |
| [Mashmokh and ACM](mashmokh-and-acm/main.tz) | [414/B](https://codeforces.com/problemset/problem/414/B) | 1400 | combinatorics, dp, number theory | 65 |
| [Balls Game](balls-game/main.tz) | [430/B](https://codeforces.com/problemset/problem/430/B) | 1400 | brute force, two pointers | 18 |
| [Pasha Maximizes](pasha-maximizes/main.tz) | [435/B](https://codeforces.com/problemset/problem/435/B) | 1400 | greedy | 46 |
| [Suffix Structures](suffix-structures/main.tz) | [448/B](https://codeforces.com/problemset/problem/448/B) | 1400 | implementation, strings | 36 |
| [Strongly Connected City](strongly-connected-city/main.tz) | [475/B](https://codeforces.com/problemset/problem/475/B) | 1400 | brute force, dfs and similar, graphs, implementation | 81 |
| [Factory](factory/main.tz) | [485/A](https://codeforces.com/problemset/problem/485/A) | 1400 | implementation, math, matrices | 23 |
| [Given Length and Sum of Digits...](given-length-and-sum-of-digits/main.tz) | [489/C](https://codeforces.com/problemset/problem/489/C) | 1400 | dp, greedy, implementation | 65 |
| [Amr and Pins](amr-and-pins/main.tz) | [507/B](https://codeforces.com/problemset/problem/507/B) | 1400 | geometry, math | 37 |
| [Permutations](permutations-513-b1/main.tz) | [513/B1](https://codeforces.com/problemset/problem/513/B1) | 1400 | brute force | 19 |
| [Drazil and Factorial](drazil-and-factorial/main.tz) | [515/C](https://codeforces.com/problemset/problem/515/C) | 1400 | greedy, math, sortings | 45 |
| [Two Buttons](two-buttons/main.tz) | [520/B](https://codeforces.com/problemset/problem/520/B) | 1400 | dfs and similar, graphs, greedy, implementation, math, shortest paths | 51 |
| [Covered Path](covered-path/main.tz) | [534/B](https://codeforces.com/problemset/problem/534/B) | 1400 | dp, greedy, math | 64 |
| [Cutting Banner](cutting-banner/main.tz) | [537/A](https://codeforces.com/problemset/problem/537/A) | 1400 | brute force, implementation | 55 |
| [Soldier and Cards](soldier-and-cards/main.tz) | [546/C](https://codeforces.com/problemset/problem/546/C) | 1400 | brute force, dfs and similar, games | 81 |
| [Preparing Olympiad](preparing-olympiad/main.tz) | [550/B](https://codeforces.com/problemset/problem/550/B) | 1400 | bitmasks, brute force | 30 |
| [Этажи](649-b/main.tz) | [649/B](https://codeforces.com/problemset/problem/649/B) | 1400 | constructive algorithms | 98 |
| [Gabriel and Caterpillar](gabriel-and-caterpillar/main.tz) | [652/A](https://codeforces.com/problemset/problem/652/A) | 1400 | implementation, math | 76 |
| [Restoring Painting](restoring-painting/main.tz) | [675/B](https://codeforces.com/problemset/problem/675/B) | 1400 | brute force, constructive algorithms, math | 58 |
| [Mike and Cellphone](mike-and-cellphone/main.tz) | [689/A](https://codeforces.com/problemset/problem/689/A) | 1400 | brute force, constructive algorithms, implementation | 94 |
| [Barnicle](barnicle/main.tz) | [697/B](https://codeforces.com/problemset/problem/697/B) | 1400 | brute force, implementation, math, strings | 42 |
| [Vacations](vacations/main.tz) | [698/A](https://codeforces.com/problemset/problem/698/A) | 1400 | dp | 88 |
| [k-th divisor](k-th-divisor/main.tz) | [762/A](https://codeforces.com/problemset/problem/762/A) | 1400 | math, number theory | 96 |
| [Draw Brackets!](draw-brackets/main.tz) | [770/D](https://codeforces.com/problemset/problem/770/D) | 1400 | *special, implementation | 40 |
| [Maximal Binary Matrix](maximal-binary-matrix/main.tz) | [803/A](https://codeforces.com/problemset/problem/803/A) | 1400 | constructive algorithms | 157 |
| [Arpa and an exam about geometry](arpa-and-an-exam-about-geometry/main.tz) | [851/B](https://codeforces.com/problemset/problem/851/B) | 1400 | geometry, math | 46 |
| [Race Against Time](race-against-time/main.tz) | [868/B](https://codeforces.com/problemset/problem/868/B) | 1400 | implementation | 133 |
| [Tic-Tac-Toe](tic-tac-toe/main.tz) | [904/B](https://codeforces.com/problemset/problem/904/B) | 1400 | - | 20 |
| [Three Garlands](three-garlands/main.tz) | [911/C](https://codeforces.com/problemset/problem/911/C) | 1400 | brute force, constructive algorithms | 67 |
| [Vile Grasshoppers](vile-grasshoppers/main.tz) | [937/B](https://codeforces.com/problemset/problem/937/B) | 1400 | brute force, math, number theory | 58 |
| [Our Tanya is Crying Out Loud](our-tanya-is-crying-out-loud/main.tz) | [940/B](https://codeforces.com/problemset/problem/940/B) | 1400 | dp, greedy | 58 |
| [String Typing](string-typing/main.tz) | [954/B](https://codeforces.com/problemset/problem/954/B) | 1400 | implementation, strings | 148 |
| [Death Stars (easy)](death-stars-easy/main.tz) | [958/A1](https://codeforces.com/problemset/problem/958/A1) | 1400 | implementation | 36 |
| [Make a Square](make-a-square/main.tz) | [962/C](https://codeforces.com/problemset/problem/962/C) | 1400 | brute force, implementation, math | 70 |
| [Birthday](birthday/main.tz) | [1068/A](https://codeforces.com/problemset/problem/1068/A) | 1400 | math | 91 |
| [New Year and the Sphere Transmission](new-year-and-the-sphere-transmission/main.tz) | [1091/C](https://codeforces.com/problemset/problem/1091/C) | 1400 | math, number theory | 22 |
| [Gourmet Cat](gourmet-cat/main.tz) | [1154/C](https://codeforces.com/problemset/problem/1154/C) | 1400 | implementation, math | 56 |
| [Inscribed Figures](inscribed-figures/main.tz) | [1156/A](https://codeforces.com/problemset/problem/1156/A) | 1400 | geometry | 30 |
| [Optimal Currency Exchange](optimal-currency-exchange/main.tz) | [1214/A](https://codeforces.com/problemset/problem/1214/A) | 1400 | brute force, math | 47 |
| [Everyone is a Winner!](everyone-is-a-winner/main.tz) | [1263/C](https://codeforces.com/problemset/problem/1263/C) | 1400 | binary search, math, meet-in-the-middle, number theory | 16 |
| [Bridge Renovation](bridge-renovation/main.tz) | [2038/L](https://codeforces.com/problemset/problem/2038/L) | 1400 | brute force, dp, greedy, math, two pointers | 27 |
| [Triangle](triangle/main.tz) | [18/A](https://codeforces.com/problemset/problem/18/A) | 1500 | brute force, geometry | 63 |
| [Sysadmin Bob](sysadmin-bob/main.tz) | [31/B](https://codeforces.com/problemset/problem/31/B) | 1500 | greedy, implementation, strings | 76 |
| [Cola](cola/main.tz) | [44/B](https://codeforces.com/problemset/problem/44/B) | 1500 | implementation | 40 |
| [Sum](sum/main.tz) | [49/B](https://codeforces.com/problemset/problem/49/B) | 1500 | math | 67 |
| [Train](train/main.tz) | [74/B](https://codeforces.com/problemset/problem/74/B) | 1500 | dp, games, greedy | 52 |
| [Trains](trains/main.tz) | [87/A](https://codeforces.com/problemset/problem/87/A) | 1500 | implementation, math | 57 |
| [Statues](statues/main.tz) | [128/A](https://codeforces.com/problemset/problem/128/A) | 1500 | dfs and similar | 46 |
| [Escape](escape/main.tz) | [148/B](https://codeforces.com/problemset/problem/148/B) | 1500 | implementation, math | 65 |
| [Burning Midnight Oil](burning-midnight-oil/main.tz) | [165/B](https://codeforces.com/problemset/problem/165/B) | 1500 | binary search, implementation | 56 |
| [Tetrahedron](tetrahedron/main.tz) | [166/E](https://codeforces.com/problemset/problem/166/E) | 1500 | dp, math, matrices | 36 |
| [Little Elephant and Interval](little-elephant-and-interval/main.tz) | [204/A](https://codeforces.com/problemset/problem/204/A) | 1500 | binary search, combinatorics, dp | 62 |
| [Polo the Penguin and Houses](polo-the-penguin-and-houses/main.tz) | [288/B](https://codeforces.com/problemset/problem/288/B) | 1500 | combinatorics | 30 |
| [QR code](qr-code/main.tz) | [290/B](https://codeforces.com/problemset/problem/290/B) | 1500 | *special, implementation | 36 |
| [Square and Rectangles](square-and-rectangles/main.tz) | [325/A](https://codeforces.com/problemset/problem/325/A) | 1500 | implementation | 68 |
| [Sheldon and Ice Pieces](sheldon-and-ice-pieces/main.tz) | [328/B](https://codeforces.com/problemset/problem/328/B) | 1500 | greedy | 36 |
| [Searching for Graph](searching-for-graph/main.tz) | [402/C](https://codeforces.com/problemset/problem/402/C) | 1500 | brute force, constructive algorithms, graphs | 21 |
| [A + B Strikes Back](a-b-strikes-back/main.tz) | [409/H](https://codeforces.com/problemset/problem/409/H) | 1500 | *special, brute force, constructive algorithms, dsu, implementation | 20 |
| [Elimination](elimination/main.tz) | [417/A](https://codeforces.com/problemset/problem/417/A) | 1500 | dp, implementation, math | 48 |
| [Kolya and Tandem Repeat](kolya-and-tandem-repeat/main.tz) | [443/B](https://codeforces.com/problemset/problem/443/B) | 1500 | brute force, implementation, strings | 34 |
| [Little Dima and Equation](little-dima-and-equation/main.tz) | [460/B](https://codeforces.com/problemset/problem/460/B) | 1500 | brute force, implementation, math, number theory | 48 |
| [Music](music/main.tz) | [569/A](https://codeforces.com/problemset/problem/569/A) | 1500 | implementation, math | 33 |
| [Kolya and Tanya](kolya-and-tanya/main.tz) | [584/B](https://codeforces.com/problemset/problem/584/B) | 1500 | combinatorics | 42 |
| [Link/Cut Tree](link-cut-tree/main.tz) | [614/A](https://codeforces.com/problemset/problem/614/A) | 1500 | brute force, implementation | 44 |
| [Pyramid of Glasses](pyramid-of-glasses/main.tz) | [676/B](https://codeforces.com/problemset/problem/676/B) | 1500 | implementation, math, math | 121 |
| [Frodo and pillows](frodo-and-pillows/main.tz) | [760/B](https://codeforces.com/problemset/problem/760/B) | 1500 | binary search, greedy | 69 |
| [Curriculum Vitae](curriculum-vitae/main.tz) | [846/A](https://codeforces.com/problemset/problem/846/A) | 1500 | brute force, implementation | 18 |
| [Pie Rules](pie-rules/main.tz) | [859/C](https://codeforces.com/problemset/problem/859/C) | 1500 | dp, games | 70 |
| [Kayaking](kayaking/main.tz) | [863/B](https://codeforces.com/problemset/problem/863/B) | 1500 | brute force, greedy, sortings | 20 |
| [Bus](bus/main.tz) | [864/C](https://codeforces.com/problemset/problem/864/C) | 1500 | greedy, implementation, math | 72 |
| [Solution for Cube](solution-for-cube/main.tz) | [887/C](https://codeforces.com/problemset/problem/887/C) | 1500 | brute force, implementation | 48 |
| [Lightsabers (easy)](lightsabers-easy/main.tz) | [958/F1](https://codeforces.com/problemset/problem/958/F1) | 1500 | implementation | 69 |
| [Candies](candies/main.tz) | [991/C](https://codeforces.com/problemset/problem/991/C) | 1500 | binary search, implementation | 69 |
| [Bishwock](bishwock/main.tz) | [991/D](https://codeforces.com/problemset/problem/991/D) | 1500 | dp, greedy | 72 |
| [Math](math/main.tz) | [1062/B](https://codeforces.com/problemset/problem/1062/B) | 1500 | greedy, math, number theory | 58 |
| [Colorful Bricks](colorful-bricks/main.tz) | [1081/C](https://codeforces.com/problemset/problem/1081/C) | 1500 | combinatorics, dp, math | 47 |
| [Ayoub and Lost Array](ayoub-and-lost-array/main.tz) | [1105/C](https://codeforces.com/problemset/problem/1105/C) | 1500 | combinatorics, dp, math | 32 |
| [Equalizing by Division (easy version)](equalizing-by-division-easy-version/main.tz) | [1213/D1](https://codeforces.com/problemset/problem/1213/D1) | 1500 | brute force, implementation | 29 |
| [Alice and the List of Presents](alice-and-the-list-of-presents/main.tz) | [1236/B](https://codeforces.com/problemset/problem/1236/B) | 1500 | combinatorics, math | 90 |
| [Tile Painting](tile-painting/main.tz) | [1242/A](https://codeforces.com/problemset/problem/1242/A) | 1500 | constructive algorithms, math, number theory | 62 |
| [Binary Search](binary-search/main.tz) | [1436/C](https://codeforces.com/problemset/problem/1436/C) | 1500 | binary search, combinatorics | 80 |
| [Garage](garage/main.tz) | [1725/G](https://codeforces.com/problemset/problem/1725/G) | 1500 | binary search, geometry, math | 22 |
| [Playoff](playoff/main.tz) | [1767/D](https://codeforces.com/problemset/problem/1767/D) | 1500 | combinatorics, constructive algorithms, dp, greedy, math | 26 |
| [Jumping Jack](jumping-jack/main.tz) | [11/B](https://codeforces.com/problemset/problem/11/B) | 1600 | math | 30 |
| [Repaintings](repaintings/main.tz) | [40/B](https://codeforces.com/problemset/problem/40/B) | 1600 | math | 70 |
| [Smallest number](smallest-number/main.tz) | [55/B](https://codeforces.com/problemset/problem/55/B) | 1600 | brute force | 60 |
| [Title](title/main.tz) | [59/C](https://codeforces.com/problemset/problem/59/C) | 1600 | expression parsing | 76 |
| [The Elder Trolls IV: Oblivon](the-elder-trolls-iv-oblivon/main.tz) | [73/A](https://codeforces.com/problemset/problem/73/A) | 1600 | greedy, math | 47 |
| [Reflection](reflection/main.tz) | [86/A](https://codeforces.com/problemset/problem/86/A) | 1600 | math | 84 |
| [Hobbits' Party](hobbits-party/main.tz) | [125/C](https://codeforces.com/problemset/problem/125/C) | 1600 | constructive algorithms, greedy | 28 |
| [Help Farmer](help-farmer/main.tz) | [142/A](https://codeforces.com/problemset/problem/142/A) | 1600 | brute force, math | 100 |
| [Martian Clock](martian-clock/main.tz) | [149/B](https://codeforces.com/problemset/problem/149/B) | 1600 | implementation | 77 |
| [Quantity of Strings](quantity-of-strings/main.tz) | [150/B](https://codeforces.com/problemset/problem/150/B) | 1600 | combinatorics, dfs and similar, graphs, math | 70 |
| [ucyhf](ucyhf/main.tz) | [171/F](https://codeforces.com/problemset/problem/171/F) | 1600 | *special, brute force, implementation, number theory | 40 |
| [Mysterious numbers - 2](mysterious-numbers-2/main.tz) | [171/G](https://codeforces.com/problemset/problem/171/G) | 1600 | *special | 15 |
| [Plate Game](plate-game/main.tz) | [197/A](https://codeforces.com/problemset/problem/197/A) | 1600 | constructive algorithms, games, math | 95 |
| [Multicolored Marbles](multicolored-marbles/main.tz) | [209/A](https://codeforces.com/problemset/problem/209/A) | 1600 | dp, math | 50 |
| [Magic Box](magic-box/main.tz) | [231/D](https://codeforces.com/problemset/problem/231/D) | 1600 | brute force, geometry | 35 |
| [LCM Challenge](lcm-challenge/main.tz) | [235/A](https://codeforces.com/problemset/problem/235/A) | 1600 | number theory | 87 |
| [Primes on Interval](primes-on-interval/main.tz) | [237/C](https://codeforces.com/problemset/problem/237/C) | 1600 | binary search, number theory, two pointers | 55 |
| [Undoubtedly Lucky Numbers](undoubtedly-lucky-numbers/main.tz) | [244/B](https://codeforces.com/problemset/problem/244/B) | 1600 | bitmasks, brute force, dfs and similar | 35 |
| [Perfect Pair](perfect-pair/main.tz) | [317/A](https://codeforces.com/problemset/problem/317/A) | 1600 | brute force | 70 |
| [Malek Dance Club](malek-dance-club/main.tz) | [319/A](https://codeforces.com/problemset/problem/319/A) | 1600 | combinatorics, math | 29 |
| [Ciel and Flowers](ciel-and-flowers/main.tz) | [322/B](https://codeforces.com/problemset/problem/322/B) | 1600 | combinatorics, math | 40 |
| [Secrets](secrets/main.tz) | [333/A](https://codeforces.com/problemset/problem/333/A) | 1600 | greedy | 28 |
| [Quiz](quiz/main.tz) | [337/C](https://codeforces.com/problemset/problem/337/C) | 1600 | binary search, greedy, math, matrices, number theory | 73 |
| [Rational Resistance](rational-resistance/main.tz) | [343/A](https://codeforces.com/problemset/problem/343/A) | 1600 | math, number theory | 53 |
| [Hamburgers](hamburgers/main.tz) | [371/C](https://codeforces.com/problemset/problem/371/C) | 1600 | binary search, brute force | 31 |
| [Making Sequences is Fun](making-sequences-is-fun/main.tz) | [373/B](https://codeforces.com/problemset/problem/373/B) | 1600 | binary search, implementation, math | 35 |
| [k-Tree](k-tree/main.tz) | [431/C](https://codeforces.com/problemset/problem/431/C) | 1600 | dp, implementation, trees | 54 |
| [Dreamoon and Sums](dreamoon-and-sums/main.tz) | [476/C](https://codeforces.com/problemset/problem/476/C) | 1600 | math | 59 |
| [Modular Equations](modular-equations/main.tz) | [495/B](https://codeforces.com/problemset/problem/495/B) | 1600 | math, number theory | 37 |
| [Gerald's Hexagon](geralds-hexagon/main.tz) | [559/A](https://codeforces.com/problemset/problem/559/A) | 1600 | brute force, geometry, math | 26 |
| [Primes or Palindromes?](primes-or-palindromes/main.tz) | [568/A](https://codeforces.com/problemset/problem/568/A) | 1600 | brute force, implementation, math, number theory | 27 |
| [Divisibility](divisibility/main.tz) | [597/A](https://codeforces.com/problemset/problem/597/A) | 1600 | math | 81 |
| [Block Towers](block-towers/main.tz) | [626/C](https://codeforces.com/problemset/problem/626/C) | 1600 | brute force, greedy, math, number theory | 78 |
| [Challenge Pennants](challenge-pennants/main.tz) | [630/G](https://codeforces.com/problemset/problem/630/G) | 1600 | combinatorics, math | 15 |
| [Buses Between Cities](buses-between-cities/main.tz) | [665/A](https://codeforces.com/problemset/problem/665/A) | 1600 | implementation | 31 |
| [The Same Calendar](the-same-calendar/main.tz) | [678/B](https://codeforces.com/problemset/problem/678/B) | 1600 | implementation | 40 |
| [Joty and Chocolate](joty-and-chocolate/main.tz) | [678/C](https://codeforces.com/problemset/problem/678/C) | 1600 | implementation, math, number theory | 185 |
| [Memory and De-Evolution](memory-and-de-evolution/main.tz) | [712/C](https://codeforces.com/problemset/problem/712/C) | 1600 | greedy, math | 76 |
| [Plus and Square Root](plus-and-square-root/main.tz) | [715/A](https://codeforces.com/problemset/problem/715/A) | 1600 | constructive algorithms, math | 5 |
| [Tennis Championship](tennis-championship/main.tz) | [735/C](https://codeforces.com/problemset/problem/735/C) | 1600 | combinatorics, constructive algorithms, greedy, math | 63 |
| [Taxes](taxes/program.tz) | [735/D](https://codeforces.com/problemset/problem/735/D) | 1600 | number theory | 85 |
| [Arpa's loud Owf and Mehrdad's evil plan](arpas-loud-owf-and-mehrdads-evil-plan/main.tz) | [741/A](https://codeforces.com/problemset/problem/741/A) | 1600 | dfs and similar, math | 88 |
| [Tram](tram/main.tz) | [746/C](https://codeforces.com/problemset/problem/746/C) | 1600 | constructive algorithms, implementation, math | 47 |
| [Code For 1](code-for-1/main.tz) | [768/B](https://codeforces.com/problemset/problem/768/B) | 1600 | constructive algorithms, dfs and similar, divide and conquer | 33 |
| [Anton and Fairy Tale](anton-and-fairy-tale/main.tz) | [785/C](https://codeforces.com/problemset/problem/785/C) | 1600 | binary search, math | 223 |
| [Really Big Numbers](really-big-numbers/main.tz) | [817/C](https://codeforces.com/problemset/problem/817/C) | 1600 | binary search, brute force, dp, math | 68 |
| [Five-In-a-Row](five-in-a-row/main.tz) | [825/B](https://codeforces.com/problemset/problem/825/B) | 1600 | brute force, implementation | 156 |
| [Luba And The Ticket](luba-and-the-ticket/main.tz) | [845/B](https://codeforces.com/problemset/problem/845/B) | 1600 | brute force, greedy, implementation | 145 |
| [Almost Identity Permutations](almost-identity-permutations/main.tz) | [888/D](https://codeforces.com/problemset/problem/888/D) | 1600 | combinatorics, dp, math | 25 |
| [Door Frames](door-frames/main.tz) | [910/B](https://codeforces.com/problemset/problem/910/B) | 1600 | greedy, implementation | 120 |
| [Party Lemonade](party-lemonade/main.tz) | [913/C](https://codeforces.com/problemset/problem/913/C) | 1600 | bitmasks, dp, greedy | 86 |
| [Cave Painting](cave-painting/main.tz) | [922/C](https://codeforces.com/problemset/problem/922/C) | 1600 | brute force, number theory | 90 |
| [Ravioli Sort](ravioli-sort/main.tz) | [952/C](https://codeforces.com/problemset/problem/952/C) | 1600 | implementation | 40 |
| [Guard Duty (easy)](guard-duty-easy/main.tz) | [958/E1](https://codeforces.com/problemset/problem/958/E1) | 1600 | brute force, geometry, greedy, math | 51 |
| [Nastya Studies Informatics](nastya-studies-informatics/main.tz) | [992/B](https://codeforces.com/problemset/problem/992/B) | 1600 | math, number theory | 108 |
| [Nastya and a Wardrobe](nastya-and-a-wardrobe/main.tz) | [992/C](https://codeforces.com/problemset/problem/992/C) | 1600 | math | 76 |
| [Two Squares](two-squares/main.tz) | [993/A](https://codeforces.com/problemset/problem/993/A) | 1600 | geometry, implementation | 124 |
| [Divide Candies](divide-candies/main.tz) | [1056/B](https://codeforces.com/problemset/problem/1056/B) | 1600 | math, number theory | 20 |
| [Sequence Transformation](sequence-transformation/main.tz) | [1059/C](https://codeforces.com/problemset/problem/1059/C) | 1600 | constructive algorithms, math | 22 |
| [Heidi and the Turing Test (Easy)](heidi-and-the-turing-test-easy/main.tz) | [1184/C1](https://codeforces.com/problemset/problem/1184/C1) | 1600 | implementation | 47 |
| [Remove the Substring (easy version)](remove-the-substring-easy-version/main.tz) | [1203/D1](https://codeforces.com/problemset/problem/1203/D1) | 1600 | greedy, implementation | 44 |
| [p-binary](p-binary/main.tz) | [1225/C](https://codeforces.com/problemset/problem/1225/C) | 1600 | bitmasks, brute force, math | 50 |
| [New Year and Permutation](new-year-and-permutation/main.tz) | [1284/C](https://codeforces.com/problemset/problem/1284/C) | 1600 | combinatorics, math | 40 |
| [Remove Adjacent](remove-adjacent/main.tz) | [1321/C](https://codeforces.com/problemset/problem/1321/C) | 1600 | brute force, constructive algorithms, greedy, strings | 47 |
| [Product 1 Modulo N](product-1-modulo-n/main.tz) | [1514/C](https://codeforces.com/problemset/problem/1514/C) | 1600 | greedy, number theory | 8 |
| [Four Segments](four-segments/main.tz) | [14/C](https://codeforces.com/problemset/problem/14/C) | 1700 | brute force, constructive algorithms, geometry, implementation, math | 110 |
| [Platforms](platforms/main.tz) | [18/B](https://codeforces.com/problemset/problem/18/B) | 1700 | brute force, math | 35 |
| [Codeforces World Finals](codeforces-world-finals/main.tz) | [30/B](https://codeforces.com/problemset/problem/30/B) | 1700 | implementation | 82 |
| [Flea](flea/main.tz) | [32/C](https://codeforces.com/problemset/problem/32/C) | 1700 | math | 34 |
| [Game of chess unfinished](game-of-chess-unfinished/main.tz) | [42/B](https://codeforces.com/problemset/problem/42/B) | 1700 | implementation | 71 |
| [Phone Number](phone-number/main.tz) | [44/H](https://codeforces.com/problemset/problem/44/H) | 1700 | dp | 27 |
| [Blog Photo](blog-photo/main.tz) | [53/B](https://codeforces.com/problemset/problem/53/B) | 1700 | binary search, implementation | 26 |
| [Bulls and Cows](bulls-and-cows/main.tz) | [63/C](https://codeforces.com/problemset/problem/63/C) | 1700 | brute force, implementation | 59 |
| [Frames](frames/main.tz) | [93/A](https://codeforces.com/problemset/problem/93/A) | 1700 | implementation | 170 |
| [Help Victoria the Wise](help-victoria-the-wise/main.tz) | [98/A](https://codeforces.com/problemset/problem/98/A) | 1700 | brute force, implementation | 48 |
| [Buns](buns/main.tz) | [106/C](https://codeforces.com/problemset/problem/106/C) | 1700 | dp | 55 |
| [Caesar's Legions](caesars-legions/main.tz) | [118/D](https://codeforces.com/problemset/problem/118/D) | 1700 | dp | 38 |
| [New Year Table](new-year-table/main.tz) | [140/A](https://codeforces.com/problemset/problem/140/A) | 1700 | geometry, math | 46 |
| [A polyline](a-polyline/main.tz) | [171/H](https://codeforces.com/problemset/problem/171/H) | 1700 | *special, implementation | 50 |
| [About Bacteria](about-bacteria/main.tz) | [198/A](https://codeforces.com/problemset/problem/198/A) | 1700 | implementation, math | 114 |
| [Clear Symmetry](clear-symmetry/main.tz) | [201/A](https://codeforces.com/problemset/problem/201/A) | 1700 | constructive algorithms, dp, math | 100 |
| [Little Girl and Maximum XOR](little-girl-and-maximum-xor/main.tz) | [276/D](https://codeforces.com/problemset/problem/276/D) | 1700 | bitmasks, dp, greedy, implementation, math | 61 |
| [Polo the Penguin and XOR operation](polo-the-penguin-and-xor-operation/main.tz) | [288/C](https://codeforces.com/problemset/problem/288/C) | 1700 | implementation, math | 23 |
| [Rectangle Puzzle II](rectangle-puzzle-ii/main.tz) | [303/B](https://codeforces.com/problemset/problem/303/B) | 1700 | implementation, math | 56 |
| [Continued Fractions](continued-fractions/main.tz) | [305/B](https://codeforces.com/problemset/problem/305/B) | 1700 | brute force, implementation, math | 49 |
| [Ciel and Robot](ciel-and-robot/main.tz) | [321/A](https://codeforces.com/problemset/problem/321/A) | 1700 | binary search, implementation, math | 66 |
| [Color the Fence](color-the-fence/main.tz) | [349/B](https://codeforces.com/problemset/problem/349/B) | 1700 | data structures, dp, greedy, implementation | 30 |
| [The Great Game](the-great-game/main.tz) | [409/A](https://codeforces.com/problemset/problem/409/A) | 1700 | *special | 35 |
| [Magnum Opus](magnum-opus/main.tz) | [409/C](https://codeforces.com/problemset/problem/409/C) | 1700 | *special | 39 |
| [Big Data](big-data/main.tz) | [409/D](https://codeforces.com/problemset/problem/409/D) | 1700 | *special | 16 |
| [Kicker](kicker/main.tz) | [411/C](https://codeforces.com/problemset/problem/411/C) | 1700 | *special, implementation | 67 |
| [Borya and Hanabi](borya-and-hanabi/main.tz) | [442/A](https://codeforces.com/problemset/problem/442/A) | 1700 | bitmasks, brute force, implementation | 54 |
| [Jzzhu and Chocolate](jzzhu-and-chocolate/main.tz) | [449/A](https://codeforces.com/problemset/problem/449/A) | 1700 | greedy, math | 92 |
| [MUH and House of Cards](muh-and-house-of-cards/main.tz) | [471/C](https://codeforces.com/problemset/problem/471/C) | 1700 | binary search, brute force, greedy, math | 28 |
| [Vasya and Chess](vasya-and-chess/main.tz) | [493/D](https://codeforces.com/problemset/problem/493/D) | 1700 | constructive algorithms, games, math | 26 |
| [Guess Your Way Out!](guess-your-way-out/main.tz) | [507/C](https://codeforces.com/problemset/problem/507/C) | 1700 | implementation, math, trees | 62 |
| [Board Game](board-game/main.tz) | [532/C](https://codeforces.com/problemset/problem/532/C) | 1700 | - | 105 |
| [Polyline](polyline/main.tz) | [617/D](https://codeforces.com/problemset/problem/617/D) | 1700 | constructive algorithms, implementation | 54 |
| [Guest From the Past](guest-from-the-past/main.tz) | [625/A](https://codeforces.com/problemset/problem/625/A) | 1700 | implementation, math | 83 |
| [XOR Equation](xor-equation/main.tz) | [627/A](https://codeforces.com/problemset/problem/627/A) | 1700 | dp, math | 71 |
| [Iterated Linear Function](iterated-linear-function/main.tz) | [678/D](https://codeforces.com/problemset/problem/678/D) | 1700 | math, number theory | 36 |
| [Robbers' watch](robbers-watch/main.tz) | [685/A](https://codeforces.com/problemset/problem/685/A) | 1700 | brute force, combinatorics, dp, math | 39 |
| [Mike and Chocolate Thieves](mike-and-chocolate-thieves/main.tz) | [689/C](https://codeforces.com/problemset/problem/689/C) | 1700 | binary search, combinatorics, math | 54 |
| [Unfair Poll](unfair-poll/main.tz) | [758/C](https://codeforces.com/problemset/problem/758/C) | 1700 | binary search, constructive algorithms, implementation, math | 111 |
| [Numbers Joke](numbers-joke/main.tz) | [784/A](https://codeforces.com/problemset/problem/784/A) | 1700 | *special | 30 |
| [Nephren gives a riddle](nephren-gives-a-riddle/program.tz) | [896/A](https://codeforces.com/problemset/problem/896/A) | 1700 | binary search | 36 |
| [Permute Digits](permute-digits/main.tz) | [915/C](https://codeforces.com/problemset/problem/915/C) | 1700 | dp, greedy | 157 |
| [Primal Sport](primal-sport/main.tz) | [923/A](https://codeforces.com/problemset/problem/923/A) | 1700 | math, number theory | 50 |
| [Petya's Exams](petyas-exams/main.tz) | [978/G](https://codeforces.com/problemset/problem/978/G) | 1700 | greedy, implementation, sortings | 77 |
| [New Year and the Permutation Concatenation](new-year-and-the-permutation-concatenation/main.tz) | [1091/D](https://codeforces.com/problemset/problem/1091/D) | 1700 | combinatorics, dp, math | 30 |
| [Trailing Loves (or L'oeufs?)](trailing-loves-or-loeufs/main.tz) | [1114/C](https://codeforces.com/problemset/problem/1114/C) | 1700 | brute force, implementation, math, number theory | 75 |
| [Coffee and Coursework (Easy version)](coffee-and-coursework-easy-version/main.tz) | [1118/D1](https://codeforces.com/problemset/problem/1118/D1) | 1700 | brute force, greedy | 26 |
| [The Beatles](the-beatles/main.tz) | [1142/A](https://codeforces.com/problemset/problem/1142/A) | 1700 | brute force, math | 37 |
| [Anadi and Domino](anadi-and-domino/main.tz) | [1210/A](https://codeforces.com/problemset/problem/1210/A) | 1700 | brute force, graphs | 57 |
| [White Sheet](white-sheet/main.tz) | [1216/C](https://codeforces.com/problemset/problem/1216/C) | 1700 | geometry, math | 134 |
| [Primes and Multiplication](primes-and-multiplication/main.tz) | [1228/C](https://codeforces.com/problemset/problem/1228/C) | 1700 | math, number theory | 50 |
| [Ivan the Fool and the Probability Theory](ivan-the-fool-and-the-probability-theory/main.tz) | [1239/A](https://codeforces.com/problemset/problem/1239/A) | 1700 | combinatorics, dp, math | 28 |
| [Aroma's Search](aromas-search/main.tz) | [1292/B](https://codeforces.com/problemset/problem/1292/B) | 1700 | brute force, constructive algorithms, geometry, greedy, implementation | 134 |
| [Baby Ehab Partitions Again](baby-ehab-partitions-again/main.tz) | [1516/C](https://codeforces.com/problemset/problem/1516/C) | 1700 | bitmasks, constructive algorithms, dp, math | 45 |
| [Domino (easy version)](domino-easy-version/main.tz) | [1551/D1](https://codeforces.com/problemset/problem/1551/D1) | 1700 | constructive algorithms, math | 92 |
| [Moamen and XOR](moamen-and-xor/main.tz) | [1557/C](https://codeforces.com/problemset/problem/1557/C) | 1700 | bitmasks, combinatorics, dp, math, matrices | 61 |
| [Up the Strip (simplified version)](up-the-strip-simplified-version/main.tz) | [1561/D1](https://codeforces.com/problemset/problem/1561/D1) | 1700 | brute force, data structures, dp, math, number theory | 20 |
| [Required Length](required-length/main.tz) | [1681/D](https://codeforces.com/problemset/problem/1681/D) | 1700 | brute force, dfs and similar, dp, hashing, shortest paths | 209 |
| [Tic-tac-toe](tic-tac-toe-3-c/main.tz) | [3/C](https://codeforces.com/problemset/problem/3/C) | 1800 | brute force, games, implementation | 175 |
| [Monitor](monitor/main.tz) | [16/C](https://codeforces.com/problemset/problem/16/C) | 1800 | binary search, number theory | 39 |
| [Harry Potter and Three Spells](harry-potter-and-three-spells/main.tz) | [65/A](https://codeforces.com/problemset/problem/65/A) | 1800 | implementation, math | 124 |
| [Very Interesting Game](very-interesting-game/main.tz) | [117/B](https://codeforces.com/problemset/problem/117/B) | 1800 | brute force, number theory | 94 |
| [Squares](squares/main.tz) | [123/B](https://codeforces.com/problemset/problem/123/B) | 1800 | math | 130 |
| [Logo Turtle](logo-turtle/main.tz) | [132/C](https://codeforces.com/problemset/problem/132/C) | 1800 | dp | 59 |
| [Help General](help-general/main.tz) | [142/B](https://codeforces.com/problemset/problem/142/B) | 1800 | constructive algorithms, greedy, implementation | 103 |
| [Lucky Number 2](lucky-number-2/main.tz) | [145/B](https://codeforces.com/problemset/problem/145/B) | 1800 | constructive algorithms | 73 |
| [Football Championship](football-championship/main.tz) | [200/C](https://codeforces.com/problemset/problem/200/C) | 1800 | brute force, implementation | 54 |
| [Mr. Bender and Square](mr-bender-and-square/main.tz) | [255/D](https://codeforces.com/problemset/problem/255/D) | 1800 | binary search, implementation, math | 60 |
| [Beautiful Numbers](beautiful-numbers/main.tz) | [300/C](https://codeforces.com/problemset/problem/300/C) | 1800 | brute force, combinatorics | 32 |
| [IQ Test](iq-test-328-a/main.tz) | [328/A](https://codeforces.com/problemset/problem/328/A) | 1800 | implementation | 46 |
| [Multiplication Table](multiplication-table/main.tz) | [448/D](https://codeforces.com/problemset/problem/448/D) | 1800 | binary search, brute force | 127 |
| [Table Decorations](table-decorations/main.tz) | [478/C](https://codeforces.com/problemset/problem/478/C) | 1800 | greedy | 42 |
| [Friends and Presents](friends-and-presents/main.tz) | [483/B](https://codeforces.com/problemset/problem/483/B) | 1800 | binary search, math | 50 |
| [Fight the Monster](fight-the-monster/main.tz) | [487/A](https://codeforces.com/problemset/problem/487/A) | 1800 | binary search, brute force, implementation | 46 |
| [Bots](bots/main.tz) | [575/H](https://codeforces.com/problemset/problem/575/H) | 1800 | combinatorics, dp, math, number theory | 20 |
| [The Big Race](the-big-race/main.tz) | [592/C](https://codeforces.com/problemset/problem/592/C) | 1800 | math | 114 |
| [Moodular Arithmetic](moodular-arithmetic/main.tz) | [603/B](https://codeforces.com/problemset/problem/603/B) | 1800 | combinatorics, dfs and similar, dsu, math, number theory | 54 |
| [Turn](turn/main.tz) | [630/M](https://codeforces.com/problemset/problem/630/M) | 1800 | geometry, math | 79 |
| [Reformat the String](reformat-the-string/main.tz) | [683/F](https://codeforces.com/problemset/problem/683/F) | 1800 | *special | 30 |
| [The Wall (medium)](the-wall-medium/main.tz) | [690/D2](https://codeforces.com/problemset/problem/690/D2) | 1800 | combinatorics | 22 |
| [INTERCALC](intercalc/main.tz) | [784/C](https://codeforces.com/problemset/problem/784/C) | 1800 | *special, implementation | 30 |
| [Heidi and Library (easy)](heidi-and-library-easy/main.tz) | [802/A](https://codeforces.com/problemset/problem/802/A) | 1800 | greedy | 27 |
| [The Golden Age](the-golden-age/main.tz) | [813/B](https://codeforces.com/problemset/problem/813/B) | 1800 | brute force, math | 85 |
| [My pretty girl Noora](my-pretty-girl-noora/main.tz) | [822/D](https://codeforces.com/problemset/problem/822/D) | 1800 | brute force, dp, greedy, math, number theory | 66 |
| [Math Show](math-show/main.tz) | [846/B](https://codeforces.com/problemset/problem/846/B) | 1800 | brute force, greedy | 84 |
| [1-2-3](1-2-3/main.tz) | [863/C](https://codeforces.com/problemset/problem/863/C) | 1800 | graphs, implementation | 31 |
| [The Intriguing Obsession](the-intriguing-obsession/main.tz) | [869/C](https://codeforces.com/problemset/problem/869/C) | 1800 | combinatorics, dp, math | 30 |
| [Maximum Subsequence](maximum-subsequence/main.tz) | [888/E](https://codeforces.com/problemset/problem/888/E) | 1800 | bitmasks, divide and conquer, meet-in-the-middle | 37 |
| [Ralph And His Magic Field](ralph-and-his-magic-field/main.tz) | [894/B](https://codeforces.com/problemset/problem/894/B) | 1800 | combinatorics, constructive algorithms, math, number theory | 29 |
| [Shovel Sale](shovel-sale/main.tz) | [899/D](https://codeforces.com/problemset/problem/899/D) | 1800 | constructive algorithms, math | 106 |
| [Bus Number](bus-number/main.tz) | [991/E](https://codeforces.com/problemset/problem/991/E) | 1800 | brute force, combinatorics, math | 61 |
| [Fun with Integers](fun-with-integers/main.tz) | [1062/D](https://codeforces.com/problemset/problem/1062/D) | 1800 | dfs and similar, graphs, implementation, math | 40 |
| [Problem for Nazar](problem-for-nazar/main.tz) | [1151/C](https://codeforces.com/problemset/problem/1151/C) | 1800 | constructive algorithms, math | 46 |
| [Neko does Maths](neko-does-maths/main.tz) | [1152/C](https://codeforces.com/problemset/problem/1152/C) | 1800 | brute force, math, number theory | 108 |
| [Digits Sequence (Hard Edition)](digits-sequence-hard-edition/main.tz) | [1177/B](https://codeforces.com/problemset/problem/1177/B) | 1800 | binary search, divide and conquer, implementation | 125 |
| [One-Based Arithmetic](one-based-arithmetic/main.tz) | [1212/F](https://codeforces.com/problemset/problem/1212/F) | 1800 | *special, brute force | 61 |
| [Garland](garland/main.tz) | [1286/A](https://codeforces.com/problemset/problem/1286/A) | 1800 | dp, greedy, sortings | 64 |
| [String Coloring (easy version)](string-coloring/program.tz) | [1296/E1](https://codeforces.com/problemset/problem/1296/E1) | 1800 | dp | 48 |
| [Count The Blocks](count-the-blocks/main.tz) | [1327/E](https://codeforces.com/problemset/problem/1327/E) | 1800 | combinatorics, dp, math | 16 |
| [Count Triangles](count-triangles/main.tz) | [1355/C](https://codeforces.com/problemset/problem/1355/C) | 1800 | binary search, implementation, math, two pointers | 35 |
| [Rock, Paper, Scissors](rock-paper-scissors-1426-e/main.tz) | [1426/E](https://codeforces.com/problemset/problem/1426/E) | 1800 | brute force, constructive algorithms, flows, greedy, math | 40 |
| [Divisible by Twenty-Five](divisible-by-twenty-five/main.tz) | [1575/D](https://codeforces.com/problemset/problem/1575/D) | 1800 | brute force, dfs and similar, dp | 74 |
| [Игра в Девятку I](i/main.tz) | [1769/D1](https://codeforces.com/problemset/problem/1769/D1) | 1800 | *special, brute force, dp | 100 |
| [Camels](camels/main.tz) | [14/E](https://codeforces.com/problemset/problem/14/E) | 1900 | dp | 40 |
| [Jabber ID](jabber-id/main.tz) | [21/A](https://codeforces.com/problemset/problem/21/A) | 1900 | implementation, strings | 98 |
| [Array](array/main.tz) | [57/C](https://codeforces.com/problemset/problem/57/C) | 1900 | combinatorics, math | 54 |
| [Dot](dot/main.tz) | [69/D](https://codeforces.com/problemset/problem/69/D) | 1900 | dp, games | 35 |
| [Lucky Permutation](lucky-permutation-121-c/main.tz) | [121/C](https://codeforces.com/problemset/problem/121/C) | 1900 | brute force, combinatorics, number theory | 64 |
| [Hot Bath](hot-bath/main.tz) | [126/A](https://codeforces.com/problemset/problem/126/A) | 1900 | binary search, brute force, math | 70 |
| [Pairs of Numbers](pairs-of-numbers/main.tz) | [134/B](https://codeforces.com/problemset/problem/134/B) | 1900 | brute force, dfs and similar, math, number theory | 49 |
| [Special Olympics](special-olympics/main.tz) | [199/B](https://codeforces.com/problemset/problem/199/B) | 1900 | geometry | 140 |
| [Solitaire](solitaire/main.tz) | [208/B](https://codeforces.com/problemset/problem/208/B) | 1900 | dfs and similar, dp | 49 |
| [Numbers](numbers-213-b/main.tz) | [213/B](https://codeforces.com/problemset/problem/213/B) | 1900 | combinatorics, dp | 91 |
| [Table](table/main.tz) | [232/B](https://codeforces.com/problemset/problem/232/B) | 1900 | bitmasks, combinatorics, dp, math | 112 |
| [Little Elephant and Elections](little-elephant-and-elections/main.tz) | [258/B](https://codeforces.com/problemset/problem/258/B) | 1900 | brute force, combinatorics, dp | 30 |
| [Permutation Sum](permutation-sum/main.tz) | [285/D](https://codeforces.com/problemset/problem/285/D) | 1900 | bitmasks, combinatorics, dp, implementation, meet-in-the-middle | 16 |
| [Cupboard and Balloons](cupboard-and-balloons/main.tz) | [342/C](https://codeforces.com/problemset/problem/342/C) | 1900 | geometry | 48 |
| [000001](000001/main.tz) | [409/F](https://codeforces.com/problemset/problem/409/F) | 1900 | *special | 64 |
| [Washer, Dryer, Folder](washer-dryer-folder/main.tz) | [452/D](https://codeforces.com/problemset/problem/452/D) | 1900 | greedy, implementation | 34 |
| [Riding in a Lift](riding-in-a-lift/main.tz) | [479/E](https://codeforces.com/problemset/problem/479/E) | 1900 | combinatorics, dp | 69 |
| [Chocolate](chocolate-490-d/main.tz) | [490/D](https://codeforces.com/problemset/problem/490/D) | 1900 | brute force, dfs and similar, math, meet-in-the-middle, number theory | 106 |
| [Vanya and Scales](vanya-and-scales/main.tz) | [552/C](https://codeforces.com/problemset/problem/552/C) | 1900 | brute force, dp, greedy, math, meet-in-the-middle, number theory | 122 |
| [Kyoya and Permutation](kyoya-and-permutation/main.tz) | [553/B](https://codeforces.com/problemset/problem/553/B) | 1900 | binary search, combinatorics, constructive algorithms, greedy, implementation, math | 65 |
| [Symmetric and Transitive](symmetric-and-transitive/main.tz) | [568/B](https://codeforces.com/problemset/problem/568/B) | 1900 | combinatorics, dp, math | 32 |
| [Once Again...](once-again/main.tz) | [582/B](https://codeforces.com/problemset/problem/582/B) | 1900 | constructive algorithms, dp, matrices | 48 |
| [Spongebob and Squares](spongebob-and-squares/main.tz) | [599/D](https://codeforces.com/problemset/problem/599/D) | 1900 | brute force, math | 80 |
| [A rectangle](a-rectangle/main.tz) | [630/E](https://codeforces.com/problemset/problem/630/E) | 1900 | math | 42 |
| [Da Vinci Powers](da-vinci-powers/main.tz) | [656/A](https://codeforces.com/problemset/problem/656/A) | 1900 | *special | 36 |
| [Ace It!](ace-it/main.tz) | [656/F](https://codeforces.com/problemset/problem/656/F) | 1900 | *special | 33 |
| [You're a Professional](youre-a-professional/main.tz) | [656/G](https://codeforces.com/problemset/problem/656/G) | 1900 | *special | 33 |
| [The Fraction](the-fraction/main.tz) | [683/G](https://codeforces.com/problemset/problem/683/G) | 1900 | *special | 20 |
| [Road to Post Office](road-to-post-office/main.tz) | [702/D](https://codeforces.com/problemset/problem/702/D) | 1900 | math | 129 |
| [New Year and Fireworks](new-year-and-fireworks/main.tz) | [750/D](https://codeforces.com/problemset/problem/750/D) | 1900 | brute force, data structures, dfs and similar, dp, implementation | 38 |
| [Touchy-Feely Palindromes](touchy-feely-palindromes/main.tz) | [784/D](https://codeforces.com/problemset/problem/784/D) | 1900 | *special, implementation | 25 |
| [Maximal GCD](maximal-gcd/main.tz) | [803/C](https://codeforces.com/problemset/problem/803/C) | 1900 | constructive algorithms, greedy, math | 131 |
| [Game of the Rows](game-of-the-rows/main.tz) | [839/B](https://codeforces.com/problemset/problem/839/B) | 1900 | brute force, greedy, implementation | 78 |
| [Mahmoud and Ehab and the xor-MST](mahmoud-and-ehab-and-the-xor-mst/main.tz) | [959/E](https://codeforces.com/problemset/problem/959/E) | 1900 | bitmasks, dp, graphs, implementation, math | 25 |
| [Open Communication](open-communication/main.tz) | [993/B](https://codeforces.com/problemset/problem/993/B) | 1900 | bitmasks, brute force | 52 |
| [Lucky Days](lucky-days/main.tz) | [1055/C](https://codeforces.com/problemset/problem/1055/C) | 1900 | math, number theory | 30 |
| [Subsequences (hard version)](subsequences-hard-version/main.tz) | [1183/H](https://codeforces.com/problemset/problem/1183/H) | 1900 | dp, strings | 70 |
| [Koa and the Beach (Easy Version)](koa-and-the-beach-easy-version/main.tz) | [1384/B1](https://codeforces.com/problemset/problem/1384/B1) | 1900 | brute force, dp, greedy | 31 |
| [Up the Strip](up-the-strip/main.tz) | [1558/B](https://codeforces.com/problemset/problem/1558/B) | 1900 | brute force, dp, math, number theory, two pointers | 33 |
| [Digital Root](digital-root/main.tz) | [10/C](https://codeforces.com/problemset/problem/10/C) | 2000 | number theory | 40 |
| [Intersection](intersection/main.tz) | [21/B](https://codeforces.com/problemset/problem/21/B) | 2000 | implementation, math | 140 |
| [Number With The Given Amount Of Divisors](number-with-the-given-amount-of-divisors/main.tz) | [27/E](https://codeforces.com/problemset/problem/27/E) | 2000 | brute force, dp, number theory | 22 |
| [What Has Dirichlet Got to Do with That?](what-has-dirichlet-got-to-do-with-that/main.tz) | [39/E](https://codeforces.com/problemset/problem/39/E) | 2000 | dp, games | 77 |
| [Crossword](crossword/main.tz) | [47/C](https://codeforces.com/problemset/problem/47/C) | 2000 | implementation | 51 |
| [Sweets Game](sweets-game/main.tz) | [63/E](https://codeforces.com/problemset/problem/63/E) | 2000 | bitmasks, dfs and similar, dp, games, implementation | 80 |
| [Beaver Game](beaver-game/main.tz) | [78/C](https://codeforces.com/problemset/problem/78/C) | 2000 | dp, games, number theory | 93 |
| [Interesting Game](interesting-game/main.tz) | [87/C](https://codeforces.com/problemset/problem/87/C) | 2000 | dp, games, math | 55 |
| [Vectors](vectors/main.tz) | [101/C](https://codeforces.com/problemset/problem/101/C) | 2000 | implementation, math | 226 |
| [Games with Rectangle](games-with-rectangle/main.tz) | [128/C](https://codeforces.com/problemset/problem/128/C) | 2000 | combinatorics, dp | 50 |
| [Playing with Superglue](playing-with-superglue/main.tz) | [176/C](https://codeforces.com/problemset/problem/176/C) | 2000 | combinatorics, constructive algorithms | 119 |
| [Number Transformation](number-transformation/main.tz) | [251/C](https://codeforces.com/problemset/problem/251/C) | 2000 | dp, greedy, number theory | 62 |
| [Maxim and Matrix](maxim-and-matrix/main.tz) | [261/C](https://codeforces.com/problemset/problem/261/C) | 2000 | constructive algorithms, dp, math | 45 |
| [Inna and Pink Pony](inna-and-pink-pony/main.tz) | [374/A](https://codeforces.com/problemset/problem/374/A) | 2000 | greedy, implementation | 47 |
| [Number Busters](number-busters/main.tz) | [382/B](https://codeforces.com/problemset/problem/382/B) | 2000 | binary search, math | 23 |
| [Roman and Numbers](roman-and-numbers/main.tz) | [401/D](https://codeforces.com/problemset/problem/401/D) | 2000 | bitmasks, brute force, combinatorics, dp, number theory | 81 |
| [Wonder Room](wonder-room/main.tz) | [466/B](https://codeforces.com/problemset/problem/466/B) | 2000 | brute force, math | 33 |
| [Red-Green Towers](red-green-towers/main.tz) | [478/D](https://codeforces.com/problemset/problem/478/D) | 2000 | dp | 32 |
| [Om Nom and Candies](om-nom-and-candies/main.tz) | [526/C](https://codeforces.com/problemset/problem/526/C) | 2000 | brute force, greedy, math | 75 |
| [Without Text](without-text/main.tz) | [656/C](https://codeforces.com/problemset/problem/656/C) | 2000 | *special | 39 |
| [Out of Controls](out-of-controls/main.tz) | [656/E](https://codeforces.com/problemset/problem/656/E) | 2000 | *special | 37 |
| [Generate a String](generate-a-string/main.tz) | [710/E](https://codeforces.com/problemset/problem/710/E) | 2000 | dfs and similar, dp | 31 |
| [PolandBall and Polygon](polandball-and-polygon/program.tz) | [755/D](https://codeforces.com/problemset/problem/755/D) | 2000 | data structures | 14 |
| [Ability To Convert](ability-to-convert/main.tz) | [758/D](https://codeforces.com/problemset/problem/758/D) | 2000 | constructive algorithms, dp, greedy, math, strings | 102 |
| [Stepan's Series](stepans-series/main.tz) | [774/J](https://codeforces.com/problemset/problem/774/J) | 2000 | *special, dp | 51 |
| [Kids' Riddle](kids-riddle/main.tz) | [784/B](https://codeforces.com/problemset/problem/784/B) | 2000 | *special | 30 |
| [Twisted Circuit](twisted-circuit/main.tz) | [784/E](https://codeforces.com/problemset/problem/784/E) | 2000 | *special, brute force, implementation | 16 |
| [Unusual Sequences](unusual-sequences/main.tz) | [900/D](https://codeforces.com/problemset/problem/900/D) | 2000 | bitmasks, combinatorics, dp, math, number theory | 25 |
| [Jamie and Binary Sequence (changed after round)](jamie-and-binary-sequence-changed-after-round/main.tz) | [916/B](https://codeforces.com/problemset/problem/916/B) | 2000 | bitmasks, greedy, math | 133 |
| [A Determined Cleanup](a-determined-cleanup/main.tz) | [933/B](https://codeforces.com/problemset/problem/933/B) | 2000 | math | 40 |
| [Greedy Arkady](greedy-arkady/main.tz) | [965/C](https://codeforces.com/problemset/problem/965/C) | 2000 | math | 25 |
| [Roman Digits](roman-digits/main.tz) | [997/B](https://codeforces.com/problemset/problem/997/B) | 2000 | brute force, combinatorics, dp, greedy, math | 42 |
| [Multicolored Markers](multicolored-markers/main.tz) | [1029/F](https://codeforces.com/problemset/problem/1029/F) | 2000 | binary search, brute force, math, number theory | 48 |
| [Tanya and Colored Candies](tanya-and-colored-candies/main.tz) | [1057/C](https://codeforces.com/problemset/problem/1057/C) | 2000 | *special, dp | 21 |
| [Clear the String](clear-the-string/main.tz) | [1132/F](https://codeforces.com/problemset/problem/1132/F) | 2000 | dp | 67 |
| [Thanos Nim](thanos-nim/main.tz) | [1147/C](https://codeforces.com/problemset/problem/1147/C) | 2000 | games | 70 |
| [Subsequences (easy version)](subsequences-easy-version/main.tz) | [1183/E](https://codeforces.com/problemset/problem/1183/E) | 2000 | dp, graphs, implementation, shortest paths | 59 |
| [Modular Stability](modular-stability/main.tz) | [1359/E](https://codeforces.com/problemset/problem/1359/E) | 2000 | combinatorics, math, number theory | 15 |
| [Bubble Strike](bubble-strike/main.tz) | [1599/C](https://codeforces.com/problemset/problem/1599/C) | 2000 | combinatorics, math, probabilities, ternary search | 36 |
| [Reverse](reverse/main.tz) | [1618/F](https://codeforces.com/problemset/problem/1618/F) | 2000 | bitmasks, constructive algorithms, dfs and similar, implementation, math, strings | 86 |
| [Chip Move](chip-move/main.tz) | [1716/D](https://codeforces.com/problemset/problem/1716/D) | 2000 | brute force, dp, math | 3 |
| [Doremy's Pegging Game](doremys-pegging-game/main.tz) | [1764/D](https://codeforces.com/problemset/problem/1764/D) | 2000 | combinatorics, dp, math | 44 |
| [Narrow Paths](narrow-paths/main.tz) | [1958/F](https://codeforces.com/problemset/problem/1958/F) | 2000 | *special, combinatorics | 14 |
| [ICPC Square](icpc-square/main.tz) | [2045/B](https://codeforces.com/problemset/problem/2045/B) | 2000 | math, number theory | 69 |
| [Chessboard Billiard](chessboard-billiard/main.tz) | [74/C](https://codeforces.com/problemset/problem/74/C) | 2100 | dfs and similar, dsu, graphs, number theory | 64 |
| [Petya and Spiders](petya-and-spiders/main.tz) | [111/C](https://codeforces.com/problemset/problem/111/C) | 2100 | bitmasks, dp, dsu | 165 |
| [Pixels](pixels/main.tz) | [209/B](https://codeforces.com/problemset/problem/209/B) | 2100 | constructive algorithms, math | 50 |
| [Crosses](crosses/main.tz) | [215/C](https://codeforces.com/problemset/problem/215/C) | 2100 | brute force, implementation | 61 |
| [Periodical Numbers](periodical-numbers/main.tz) | [215/E](https://codeforces.com/problemset/problem/215/E) | 2100 | combinatorics, dp, number theory | 47 |
| [Unsolvable](unsolvable/main.tz) | [225/E](https://codeforces.com/problemset/problem/225/E) | 2100 | math, number theory | 40 |
| [Yet Another Number Game](yet-another-number-game/main.tz) | [282/D](https://codeforces.com/problemset/problem/282/D) | 2100 | dp, games | 117 |
| [Greg and Friends](greg-and-friends/program.tz) | [295/C](https://codeforces.com/problemset/problem/295/C) | 2100 | graphs | 44 |
| [White, Black and White Again](white-black-and-white-again/main.tz) | [306/C](https://codeforces.com/problemset/problem/306/C) | 2100 | combinatorics, number theory | 31 |
| [Vasily the Bear and Beautiful Strings](vasily-the-bear-and-beautiful-strings/main.tz) | [336/D](https://codeforces.com/problemset/problem/336/D) | 2100 | combinatorics, math, number theory | 94 |
| [Anya and Cubes](anya-and-cubes/main.tz) | [525/E](https://codeforces.com/problemset/problem/525/E) | 2100 | binary search, bitmasks, brute force, dp, math, meet-in-the-middle | 102 |
| [GukiZ and Binary Operations](gukiz-and-binary-operations/program.tz) | [551/D](https://codeforces.com/problemset/problem/551/D) | 2100 | combinatorics | 70 |
| [Lengthening Sticks](lengthening-sticks/main.tz) | [571/A](https://codeforces.com/problemset/problem/571/A) | 2100 | combinatorics, implementation, math | 43 |
| [Hexagons](hexagons/main.tz) | [615/E](https://codeforces.com/problemset/problem/615/E) | 2100 | binary search, implementation, math | 135 |
| [Rosetta Problem](rosetta-problem/main.tz) | [656/D](https://codeforces.com/problemset/problem/656/D) | 2100 | *special | 25 |
| [The Wall (hard)](the-wall-hard/main.tz) | [690/D3](https://codeforces.com/problemset/problem/690/D3) | 2100 | dp | 27 |
| [The Holmes Children](the-holmes-children/main.tz) | [776/E](https://codeforces.com/problemset/problem/776/E) | 2100 | math, number theory | 103 |
| [Vasya's Function](vasyas-function/main.tz) | [837/E](https://codeforces.com/problemset/problem/837/E) | 2100 | binary search, implementation, math | 46 |
| [Berland Elections](berland-elections/main.tz) | [847/F](https://codeforces.com/problemset/problem/847/F) | 2100 | greedy, sortings | 114 |
| [Congruence Equation](congruence-equation/main.tz) | [919/E](https://codeforces.com/problemset/problem/919/E) | 2100 | chinese remainder theorem, math, number theory | 60 |
| [Sand Fortress](sand-fortress/main.tz) | [985/D](https://codeforces.com/problemset/problem/985/D) | 2100 | binary search, constructive algorithms, math | 26 |
| [Divisibility by 25](divisibility-by-25/main.tz) | [988/E](https://codeforces.com/problemset/problem/988/E) | 2100 | brute force, greedy | 52 |
| [Inverse Coloring](inverse-coloring/main.tz) | [1027/E](https://codeforces.com/problemset/problem/1027/E) | 2100 | combinatorics, dp, math | 41 |
| [The Unbearable Lightness of Weights](the-unbearable-lightness-of-weights/main.tz) | [1032/E](https://codeforces.com/problemset/problem/1032/E) | 2100 | dp, math | 31 |
| [Magic Gems](magic-gems/main.tz) | [1117/D](https://codeforces.com/problemset/problem/1117/D) | 2100 | dp, math, matrices | 37 |
| [Frog Jumping](frog-jumping/main.tz) | [1146/D](https://codeforces.com/problemset/problem/1146/D) | 2100 | dfs and similar, math, number theory | 74 |
| [Neko and Aki's Prank](neko-and-akis-prank/main.tz) | [1152/D](https://codeforces.com/problemset/problem/1152/D) | 2100 | dp, greedy, trees | 38 |
| [Playlist for Polycarp (easy version)](playlist-for-polycarp-easy-version/main.tz) | [1185/G1](https://codeforces.com/problemset/problem/1185/G1) | 2100 | bitmasks, combinatorics, dp | 109 |
| [OpenStreetMap](openstreetmap/main.tz) | [1195/E](https://codeforces.com/problemset/problem/1195/E) | 2100 | data structures, two pointers | 33 |
| [Common Number](common-number/main.tz) | [1271/E](https://codeforces.com/problemset/problem/1271/E) | 2100 | binary search, combinatorics, dp, math | 101 |
| [Height All the Same](height-all-the-same/main.tz) | [1332/E](https://codeforces.com/problemset/problem/1332/E) | 2100 | combinatorics, constructive algorithms, math, matrices | 58 |
| [Subsequences of Length Two](subsequences-of-length-two/main.tz) | [1409/F](https://codeforces.com/problemset/problem/1409/F) | 2100 | dp, strings | 50 |
| [Arena](arena/main.tz) | [1606/E](https://codeforces.com/problemset/problem/1606/E) | 2100 | combinatorics, dp, math | 87 |
| [Carry Bit](carry-bit/main.tz) | [1761/D](https://codeforces.com/problemset/problem/1761/D) | 2100 | combinatorics, math | 43 |
| [Happy Sets](happy-sets/main.tz) | [1866/H](https://codeforces.com/problemset/problem/1866/H) | 2100 | combinatorics | 20 |
| [Synchrophasotron](synchrophasotron/main.tz) | [68/C](https://codeforces.com/problemset/problem/68/C) | 2200 | brute force | 82 |
| [Double Happiness](double-happiness/main.tz) | [113/C](https://codeforces.com/problemset/problem/113/C) | 2200 | brute force, math, number theory | 61 |
| [The Minimum Number of Variables](the-minimum-number-of-variables/main.tz) | [279/D](https://codeforces.com/problemset/problem/279/D) | 2200 | bitmasks, dp | 70 |
| [Shifting](shifting/main.tz) | [286/B](https://codeforces.com/problemset/problem/286/B) | 2200 | implementation | 16 |
| [Tidying Up](tidying-up/main.tz) | [316/C1](https://codeforces.com/problemset/problem/316/C1) | 2200 | flows | 23 |
| [Divisor Tree](divisor-tree/main.tz) | [337/E](https://codeforces.com/problemset/problem/337/E) | 2200 | brute force, number theory, trees | 41 |
| [Free Market](free-market/main.tz) | [364/B](https://codeforces.com/problemset/problem/364/B) | 2200 | dp, greedy | 44 |
| [Divisors](divisors/main.tz) | [448/E](https://codeforces.com/problemset/problem/448/E) | 2200 | brute force, dfs and similar, implementation, number theory | 32 |
| [The Maths Lecture](the-maths-lecture/main.tz) | [507/D](https://codeforces.com/problemset/problem/507/D) | 2200 | dp, implementation | 79 |
| [Mike and Frog](mike-and-frog/main.tz) | [547/A](https://codeforces.com/problemset/problem/547/A) | 2200 | brute force, greedy, implementation, math | 75 |
| [Sum of Remainders](sum-of-remainders/main.tz) | [616/E](https://codeforces.com/problemset/problem/616/E) | 2200 | implementation, math, number theory | 23 |
| [Bear and Tower of Cubes](bear-and-tower-of-cubes/main.tz) | [679/B](https://codeforces.com/problemset/problem/679/B) | 2200 | binary search, dp, greedy | 45 |
| [Memory and Scores](memory-and-scores/main.tz) | [712/D](https://codeforces.com/problemset/problem/712/D) | 2200 | combinatorics, dp, math | 67 |
| [Felicity's Big Secret Revealed](felicitys-big-secret-revealed/main.tz) | [757/D](https://codeforces.com/problemset/problem/757/D) | 2200 | bitmasks, dp | 104 |
| [Product transformation](product-transformation/main.tz) | [852/F](https://codeforces.com/problemset/problem/852/F) | 2200 | combinatorics, math, number theory | 9 |
| [New Year and Arbitrary Arrangement](new-year-and-arbitrary-arrangement/main.tz) | [908/D](https://codeforces.com/problemset/problem/908/D) | 2200 | dp, math, probabilities | 24 |
| [Little C Loves 3 II](little-c-loves-3-ii/main.tz) | [1034/B](https://codeforces.com/problemset/problem/1034/B) | 2200 | brute force, constructive algorithms, flows, graph matchings | 52 |
| [Three Pieces](three-pieces/main.tz) | [1065/D](https://codeforces.com/problemset/problem/1065/D) | 2200 | dfs and similar, dp, shortest paths | 98 |
| [Makoto and a Blackboard](makoto-and-a-blackboard/main.tz) | [1097/D](https://codeforces.com/problemset/problem/1097/D) | 2200 | dp, math, number theory, probabilities | 44 |
| [Kate and imperfection](kate-and-imperfection/main.tz) | [1333/F](https://codeforces.com/problemset/problem/1333/F) | 2200 | greedy, implementation, math, number theory, sortings, two pointers | 25 |
| [Water Level](water-level/main.tz) | [1461/E](https://codeforces.com/problemset/problem/1461/E) | 2200 | brute force, graphs, greedy, implementation, math | 98 |
| [Knitting Batik](knitting-batik/main.tz) | [1575/K](https://codeforces.com/problemset/problem/1575/K) | 2200 | implementation, math | 30 |
| [Power Board](power-board/main.tz) | [1646/E](https://codeforces.com/problemset/problem/1646/E) | 2200 | brute force, dp, math, number theory | 144 |
| [Star MST](star-mst/main.tz) | [1657/E](https://codeforces.com/problemset/problem/1657/E) | 2200 | combinatorics, dp, graph matchings, math | 90 |
| [Madoka and The Best University](madoka-and-the-best-university/main.tz) | [1717/E](https://codeforces.com/problemset/problem/1717/E) | 2200 | math, number theory | 17 |
| [Node Pairs](node-pairs/main.tz) | [1763/E](https://codeforces.com/problemset/problem/1763/E) | 2200 | dp, graphs, math, number theory | 65 |
| [Minibuses on Venus (easy version)](minibuses-on-venus-easy-version/main.tz) | [1808/E1](https://codeforces.com/problemset/problem/1808/E1) | 2200 | combinatorics, divide and conquer, dp | 62 |
| [Combinatorics Problem](combinatorics-problem/main.tz) | [1832/E](https://codeforces.com/problemset/problem/1832/E) | 2200 | brute force, combinatorics, dp | 21 |
| [Balanced String](balanced-string/main.tz) | [1860/D](https://codeforces.com/problemset/problem/1860/D) | 2200 | dp | 58 |
| [Card Game](card-game-2025-e/main.tz) | [2025/E](https://codeforces.com/problemset/problem/2025/E) | 2200 | combinatorics, dp, fft, greedy, math | 51 |
| [Interesting Graph and Apples](interesting-graph-and-apples/main.tz) | [9/E](https://codeforces.com/problemset/problem/9/E) | 2300 | dfs and similar, dsu, graphs | 66 |
| [Berland Square](berland-square/main.tz) | [40/C](https://codeforces.com/problemset/problem/40/C) | 2300 | implementation, math | 73 |
| [Square Equation Roots](square-equation-roots/main.tz) | [50/E](https://codeforces.com/problemset/problem/50/E) | 2300 | math | 50 |
| [Evacuation](evacuation/main.tz) | [78/E](https://codeforces.com/problemset/problem/78/E) | 2300 | flows, graphs, shortest paths | 71 |
| [Petya and Coloring](petya-and-coloring/main.tz) | [111/D](https://codeforces.com/problemset/problem/111/D) | 2300 | combinatorics, dp | 41 |
| [Divisibility Rules](divisibility-rules/main.tz) | [180/B](https://codeforces.com/problemset/problem/180/B) | 2300 | math, number theory | 106 |
| [Wall Bars](wall-bars/main.tz) | [268/D](https://codeforces.com/problemset/problem/268/D) | 2300 | dp | 18 |
| [PE Lesson](pe-lesson/main.tz) | [316/D1](https://codeforces.com/problemset/problem/316/D1) | 2300 | brute force, dp | 15 |
| [Game with Powers](game-with-powers/main.tz) | [317/D](https://codeforces.com/problemset/problem/317/D) | 2300 | dp, games | 81 |
| [Axis Walking](axis-walking/main.tz) | [327/E](https://codeforces.com/problemset/problem/327/E) | 2300 | bitmasks, combinatorics, constructive algorithms, dp, meet-in-the-middle | 50 |
| [Bear in the Field](bear-in-the-field/main.tz) | [385/E](https://codeforces.com/problemset/problem/385/E) | 2300 | math, matrices | 50 |
| [Guess the Tree](guess-the-tree/program.tz) | [429/C](https://codeforces.com/problemset/problem/429/C) | 2300 | trees | 25 |
| [Square Tiling](square-tiling/main.tz) | [432/E](https://codeforces.com/problemset/problem/432/E) | 2300 | constructive algorithms, greedy | 40 |
| [DZY Loves FFT](dzy-loves-fft/main.tz) | [444/B](https://codeforces.com/problemset/problem/444/B) | 2300 | probabilities | 8 |
| [Devu and Flowers](devu-and-flowers/main.tz) | [451/E](https://codeforces.com/problemset/problem/451/E) | 2300 | bitmasks, combinatorics, number theory | 72 |
| [Collective Mindsets (medium)](collective-mindsets-medium/main.tz) | [690/A2](https://codeforces.com/problemset/problem/690/A2) | 2300 | - | 31 |
| [ZS and The Birthday Paradox](zs-and-the-birthday-paradox/main.tz) | [711/E](https://codeforces.com/problemset/problem/711/E) | 2300 | math, number theory, probabilities | 139 |
| [Barrels and boxes](barrels-and-boxes/main.tz) | [768/F](https://codeforces.com/problemset/problem/768/F) | 2300 | brute force, combinatorics, math, number theory, probabilities | 72 |
| [Downloading B++](downloading-b/main.tz) | [883/C](https://codeforces.com/problemset/problem/883/C) | 2300 | binary search, implementation | 122 |
| [Coprime Arrays](coprime-arrays/main.tz) | [915/G](https://codeforces.com/problemset/problem/915/G) | 2300 | math, number theory | 55 |
| [Segment Sum](segment-sum/main.tz) | [1073/E](https://codeforces.com/problemset/problem/1073/E) | 2300 | bitmasks, combinatorics, dp, math | 65 |
| [Knapsack](knapsack/main.tz) | [1132/E](https://codeforces.com/problemset/problem/1132/E) | 2300 | dfs and similar, dp, greedy | 91 |
| [Steps to One](steps-to-one/main.tz) | [1139/D](https://codeforces.com/problemset/problem/1139/D) | 2300 | dp, math, number theory, probabilities | 109 |
| [Sonya and Informatics](sonya-and-informatics/main.tz) | [1151/F](https://codeforces.com/problemset/problem/1151/F) | 2300 | combinatorics, dp, matrices, probabilities | 77 |
| [Nauuo and Pictures (easy version)](nauuo-and-pictures-easy-version/main.tz) | [1172/C1](https://codeforces.com/problemset/problem/1172/C1) | 2300 | dp, probabilities | 75 |
| [Product Oriented Recurrence](product-oriented-recurrence/main.tz) | [1182/E](https://codeforces.com/problemset/problem/1182/E) | 2300 | dp, math, matrices, number theory | 45 |
| [Natasha, Sasha and the Prefix Sums](natasha-sasha-and-the-prefix-sums/main.tz) | [1204/E](https://codeforces.com/problemset/problem/1204/E) | 2300 | combinatorics, dp, math, number theory | 36 |
| [Another Filling the Grid](another-filling-the-grid/main.tz) | [1228/E](https://codeforces.com/problemset/problem/1228/E) | 2300 | combinatorics, dp, math | 33 |
| [Placing Rooks](placing-rooks/main.tz) | [1342/E](https://codeforces.com/problemset/problem/1342/E) | 2300 | combinatorics, fft, math | 34 |
| [Robot Cleaner Revisit](robot-cleaner-revisit/main.tz) | [1623/D](https://codeforces.com/problemset/problem/1623/D) | 2300 | implementation, math, probabilities | 78 |
| [LCM Sum (easy version)](lcm-sum-easy-version/main.tz) | [1712/E1](https://codeforces.com/problemset/problem/1712/E1) | 2300 | binary search, brute force, combinatorics, math, number theory, two pointers | 17 |
| [Partial Sorting](partial-sorting/main.tz) | [1768/E](https://codeforces.com/problemset/problem/1768/E) | 2300 | combinatorics, math, number theory | 45 |
| [Sheet Music](sheet-music/main.tz) | [2041/H](https://codeforces.com/problemset/problem/2041/H) | 2300 | combinatorics, dp, math | 17 |
| [Hide-and-Seek](hide-and-seek/main.tz) | [32/E](https://codeforces.com/problemset/problem/32/E) | 2400 | geometry, implementation | 80 |
| [Inverse Function](inverse-function/main.tz) | [39/G](https://codeforces.com/problemset/problem/39/G) | 2400 | implementation | 41 |
| [Numbers](numbers/main.tz) | [83/D](https://codeforces.com/problemset/problem/83/D) | 2400 | dp, math, number theory | 117 |
| [Crime Management](crime-management/main.tz) | [107/D](https://codeforces.com/problemset/problem/107/D) | 2400 | dp, graphs, matrices | 78 |
| [Flatland Fencing](flatland-fencing/main.tz) | [154/D](https://codeforces.com/problemset/problem/154/D) | 2400 | games, math | 54 |
| [Abracadabra](abracadabra/main.tz) | [161/C](https://codeforces.com/problemset/problem/161/C) | 2400 | divide and conquer | 62 |
| [Anniversary](anniversary/main.tz) | [226/C](https://codeforces.com/problemset/problem/226/C) | 2400 | data structures, implementation, math, matrices, number theory | 150 |
| [Dima and Figure](dima-and-figure/main.tz) | [273/D](https://codeforces.com/problemset/problem/273/D) | 2400 | dp | 44 |
| [Cube Problem](cube-problem/main.tz) | [293/C](https://codeforces.com/problemset/problem/293/C) | 2400 | brute force, math, number theory | 64 |
| [Greg and Caves](greg-and-caves/main.tz) | [295/D](https://codeforces.com/problemset/problem/295/D) | 2400 | combinatorics, dp | 33 |
| [Game with Strings](game-with-strings/main.tz) | [354/B](https://codeforces.com/problemset/problem/354/B) | 2400 | bitmasks, dp, games | 40 |
| [Alice, Bob, Oranges and Apples](alice-bob-oranges-and-apples/main.tz) | [585/C](https://codeforces.com/problemset/problem/585/C) | 2400 | number theory | 54 |
| [Rat Kwesh and Cheese](rat-kwesh-and-cheese/main.tz) | [621/D](https://codeforces.com/problemset/problem/621/D) | 2400 | brute force, constructive algorithms, math | 152 |
| [Four Divisors](four-divisors/main.tz) | [665/F](https://codeforces.com/problemset/problem/665/F) | 2400 | data structures, dp, math, number theory, sortings, two pointers | 27 |
| [Hongcow Buys a Deck of Cards](hongcow-buys-a-deck-of-cards/main.tz) | [744/C](https://codeforces.com/problemset/problem/744/C) | 2400 | bitmasks, brute force, dp | 294 |
| [Geometrical Progression](geometrical-progression/main.tz) | [758/F](https://codeforces.com/problemset/problem/758/F) | 2400 | brute force, math, number theory | 109 |
| [Maximum Element](maximum-element/main.tz) | [886/E](https://codeforces.com/problemset/problem/886/E) | 2400 | combinatorics, dp, math | 41 |
| [Team Work](team-work/main.tz) | [932/E](https://codeforces.com/problemset/problem/932/E) | 2400 | combinatorics, dp, math | 50 |
| [Cutlet](cutlet/main.tz) | [939/F](https://codeforces.com/problemset/problem/939/F) | 2400 | data structures, dp | 63 |
| [Fibonacci String Subsequences](fibonacci-string-subsequences/main.tz) | [946/F](https://codeforces.com/problemset/problem/946/F) | 2400 | combinatorics, dp, matrices | 58 |
| [2 + 2 != 4](2-2-4/main.tz) | [952/F](https://codeforces.com/problemset/problem/952/F) | 2400 | - | 25 |
| [Kuro and Topological Parity](kuro-and-topological-parity/main.tz) | [979/E](https://codeforces.com/problemset/problem/979/E) | 2400 | dp | 89 |
| [Lucky Tickets](lucky-tickets/main.tz) | [1096/G](https://codeforces.com/problemset/problem/1096/G) | 2400 | divide and conquer, dp, fft | 114 |
| [Sasha and Interesting Fact from Graph Theory](sasha-and-interesting-fact-from-graph-theory/main.tz) | [1109/D](https://codeforces.com/problemset/problem/1109/D) | 2400 | brute force, combinatorics, dp, math, trees | 30 |
| [Balanced Binary Search Trees](balanced-binary-search-trees/main.tz) | [1237/E](https://codeforces.com/problemset/problem/1237/E) | 2400 | dp, math | 84 |
| [Abnormal Permutation Pairs (easy version)](abnormal-permutation-pairs-easy-version/main.tz) | [1542/E1](https://codeforces.com/problemset/problem/1542/E1) | 2400 | combinatorics, dp, fft, math | 56 |
| [Jee, You See?](jee-you-see/main.tz) | [1670/F](https://codeforces.com/problemset/problem/1670/F) | 2400 | bitmasks, combinatorics, dp | 52 |
| [FTL](ftl/main.tz) | [1743/E](https://codeforces.com/problemset/problem/1743/E) | 2400 | binary search, dp | 70 |
| [Wooden Spoon](wooden-spoon/main.tz) | [1784/D](https://codeforces.com/problemset/problem/1784/D) | 2400 | combinatorics, dp | 10 |
| [Divisors and Table](divisors-and-table/main.tz) | [1792/E](https://codeforces.com/problemset/problem/1792/E) | 2400 | brute force, dfs and similar, dp, number theory | 62 |
| [Lihmuf Balling](lihmuf-balling/main.tz) | [1866/L](https://codeforces.com/problemset/problem/1866/L) | 2400 | binary search, brute force, math | 39 |
| [Balance](balance/main.tz) | [17/C](https://codeforces.com/problemset/problem/17/C) | 2500 | dp | 42 |
| [Goats and Wolves](goats-and-wolves/main.tz) | [45/F](https://codeforces.com/problemset/problem/45/F) | 2500 | greedy | 104 |
| [Dead Ends](dead-ends/main.tz) | [53/E](https://codeforces.com/problemset/problem/53/E) | 2500 | bitmasks, dp | 32 |
| [Genetic engineering](genetic-engineering/main.tz) | [86/C](https://codeforces.com/problemset/problem/86/C) | 2500 | dp, string suffix structures, trees | 95 |
| [Flags](flags/main.tz) | [93/D](https://codeforces.com/problemset/problem/93/D) | 2500 | dp, math, matrices | 90 |
| [Lift and Throw](lift-and-throw/main.tz) | [105/E](https://codeforces.com/problemset/problem/105/E) | 2500 | brute force | 82 |
| [Little Elephant and Triangle](little-elephant-and-triangle/main.tz) | [220/D](https://codeforces.com/problemset/problem/220/D) | 2500 | geometry, math | 61 |
| [Shaass and Painter Robot](shaass-and-painter-robot/main.tz) | [294/D](https://codeforces.com/problemset/problem/294/D) | 2500 | brute force, implementation, number theory | 68 |
| [Jeff and Brackets](jeff-and-brackets/main.tz) | [351/C](https://codeforces.com/problemset/problem/351/C) | 2500 | dp, matrices | 28 |
| [Olympic Games](olympic-games/main.tz) | [401/E](https://codeforces.com/problemset/problem/401/E) | 2500 | math | 60 |
| [Sereja and Sets](sereja-and-sets/main.tz) | [425/E](https://codeforces.com/problemset/problem/425/E) | 2500 | dp | 29 |
| [Two Arithmetic Progressions](two-arithmetic-progressions/main.tz) | [710/D](https://codeforces.com/problemset/problem/710/D) | 2500 | math, number theory | 137 |
| [Igor and Interesting Numbers](igor-and-interesting-numbers/main.tz) | [747/F](https://codeforces.com/problemset/problem/747/F) | 2500 | brute force, combinatorics, dp, math | 102 |
| [Bear and Company](bear-and-company/main.tz) | [771/D](https://codeforces.com/problemset/problem/771/D) | 2500 | dp | 73 |
| [Anti-Palindromize](anti-palindromize/main.tz) | [884/F](https://codeforces.com/problemset/problem/884/F) | 2500 | flows, graphs, greedy | 122 |
| [Sky Full of Stars](sky-full-of-stars/main.tz) | [997/C](https://codeforces.com/problemset/problem/997/C) | 2500 | combinatorics, math | 42 |
| [The Neutral Zone](the-neutral-zone/main.tz) | [1017/F](https://codeforces.com/problemset/problem/1017/F) | 2500 | brute force, math | 18 |
| [The Top Scorer](the-top-scorer/main.tz) | [1096/E](https://codeforces.com/problemset/problem/1096/E) | 2500 | combinatorics, dp, math, probabilities | 23 |
| [Ehab and the Expected GCD Problem](ehab-and-the-expected-gcd-problem/main.tz) | [1174/E](https://codeforces.com/problemset/problem/1174/E) | 2500 | combinatorics, dp, math, number theory | 70 |
| [Gang Up](gang-up/main.tz) | [1187/G](https://codeforces.com/problemset/problem/1187/G) | 2500 | flows, graphs | 56 |
| [Battle Lemmings](battle-lemmings/main.tz) | [1420/E](https://codeforces.com/problemset/problem/1420/E) | 2500 | dp, greedy | 26 |
| [Painting Numbers](painting-numbers/main.tz) | [1488/G](https://codeforces.com/problemset/problem/1488/G) | 2500 | *special, data structures, greedy, number theory | 10 |
| [Baby Ehab Plays with Permutations](baby-ehab-plays-with-permutations/main.tz) | [1516/E](https://codeforces.com/problemset/problem/1516/E) | 2500 | combinatorics, dp, math | 35 |
| [Sports Betting](sports-betting/main.tz) | [1556/F](https://codeforces.com/problemset/problem/1556/F) | 2500 | bitmasks, combinatorics, dp, graphs, math, probabilities | 27 |
| [Multiset of Strings](multiset-of-strings/main.tz) | [1709/F](https://codeforces.com/problemset/problem/1709/F) | 2500 | bitmasks, brute force, dp, fft, flows, graphs, math, meet-in-the-middle, trees | 33 |
| [Function Sum](function-sum/main.tz) | [1731/F](https://codeforces.com/problemset/problem/1731/F) | 2500 | brute force, combinatorics, dp, fft, math | 93 |
| [Minibuses on Venus (medium version)](minibuses-on-venus-medium-version/main.tz) | [1808/E2](https://codeforces.com/problemset/problem/1808/E2) | 2500 | combinatorics, divide and conquer, dp, matrices | 88 |
| [Beads](beads/main.tz) | [8/E](https://codeforces.com/problemset/problem/8/E) | 2600 | dp, graphs | 70 |
| [Triangles](triangles/main.tz) | [15/E](https://codeforces.com/problemset/problem/15/E) | 2600 | combinatorics, dp | 60 |
| [Number Challenge](number-challenge/main.tz) | [235/E](https://codeforces.com/problemset/problem/235/E) | 2600 | combinatorics, dp, implementation, math, number theory | 102 |
| [Dima and Game](dima-and-game/main.tz) | [273/E](https://codeforces.com/problemset/problem/273/E) | 2600 | dp, games | 50 |
| [Positions in Permutations](positions-in-permutations/main.tz) | [285/E](https://codeforces.com/problemset/problem/285/E) | 2600 | combinatorics, dp, math | 49 |
| [Rotatable Number](rotatable-number/main.tz) | [303/D](https://codeforces.com/problemset/problem/303/D) | 2600 | math, number theory | 57 |
| [Circling Round Treasures](circling-round-treasures/main.tz) | [375/C](https://codeforces.com/problemset/problem/375/C) | 2600 | bitmasks, shortest paths | 142 |
| [Ksenia and Combinatorics](ksenia-and-combinatorics/main.tz) | [382/E](https://codeforces.com/problemset/problem/382/E) | 2600 | combinatorics, dp | 66 |
| [Superhero's Job](superheros-job/main.tz) | [541/D](https://codeforces.com/problemset/problem/541/D) | 2600 | - | 84 |
| [The Sum of the k-th Powers](the-sum-of-the-k-th-powers/main.tz) | [622/F](https://codeforces.com/problemset/problem/622/F) | 2600 | math | 21 |
| [An unavoidable detour for home](an-unavoidable-detour-for-home/main.tz) | [814/E](https://codeforces.com/problemset/problem/814/E) | 2600 | combinatorics, dp, graphs, shortest paths | 40 |
| [Willem, Chtholly and Seniorious](willem-chtholly-and-seniorious/main.tz) | [896/C](https://codeforces.com/problemset/problem/896/C) | 2600 | data structures, probabilities | 7 |
| [Billiard](billiard/main.tz) | [982/E](https://codeforces.com/problemset/problem/982/E) | 2600 | geometry, number theory | 101 |
| [X-mouse in the Campus](x-mouse-in-the-campus/main.tz) | [1027/G](https://codeforces.com/problemset/problem/1027/G) | 2600 | bitmasks, math, number theory | 143 |
| [Candies for Children](candies-for-children/main.tz) | [1063/D](https://codeforces.com/problemset/problem/1063/D) | 2600 | brute force, math | 54 |
| [Serval and Bonus Problem](serval-and-bonus-problem/main.tz) | [1153/F](https://codeforces.com/problemset/problem/1153/F) | 2600 | combinatorics, dp, math, probabilities | 60 |
| [Playlist for Polycarp (hard version)](playlist-for-polycarp-hard-version/main.tz) | [1185/G2](https://codeforces.com/problemset/problem/1185/G2) | 2600 | combinatorics, dp | 105 |
| [Wise Men (Easy Version)](wise-men-easy-version/main.tz) | [1326/F1](https://codeforces.com/problemset/problem/1326/F1) | 2600 | bitmasks, brute force, dp, meet-in-the-middle | 7 |
| [Crypto Lights](crypto-lights/main.tz) | [1523/E](https://codeforces.com/problemset/problem/1523/E) | 2600 | combinatorics, dp, math, probabilities | 57 |
| [Omkar and Akmar](omkar-and-akmar/main.tz) | [1536/F](https://codeforces.com/problemset/problem/1536/F) | 2600 | chinese remainder theorem, combinatorics, constructive algorithms, fft, games, geometry, math, meet-in-the-middle, string suffix structures | 86 |
| [Mathematics Curriculum](mathematics-curriculum/main.tz) | [1580/B](https://codeforces.com/problemset/problem/1580/B) | 2600 | brute force, combinatorics, dp, trees | 46 |
| [Formalism for Formalism](formalism-for-formalism/main.tz) | [1679/F](https://codeforces.com/problemset/problem/1679/F) | 2600 | bitmasks, dp, math | 22 |
| [Tree Sum](tree-sum/main.tz) | [1762/E](https://codeforces.com/problemset/problem/1762/E) | 2600 | combinatorics, math, trees | 25 |
| [Card Guessing](card-guessing/main.tz) | [1765/C](https://codeforces.com/problemset/problem/1765/C) | 2600 | combinatorics, dp, probabilities | 60 |
| [Timber](timber/main.tz) | [1821/F](https://codeforces.com/problemset/problem/1821/F) | 2600 | combinatorics, dp, fft, math | 99 |
| [Lucky Interval](lucky-interval/main.tz) | [109/E](https://codeforces.com/problemset/problem/109/E) | 2700 | brute force, math | 166 |
| [Sleeping](sleeping/main.tz) | [113/E](https://codeforces.com/problemset/problem/113/E) | 2700 | combinatorics, implementation, math | 50 |
| [Liars and Serge](liars-and-serge/main.tz) | [256/D](https://codeforces.com/problemset/problem/256/D) | 2700 | dp | 100 |
| [Tennis Rackets](tennis-rackets/main.tz) | [308/D](https://codeforces.com/problemset/problem/308/D) | 2700 | - | 26 |
| [Vasily the Bear and Painting Square](vasily-the-bear-and-painting-square/main.tz) | [336/E](https://codeforces.com/problemset/problem/336/E) | 2700 | bitmasks, combinatorics, dp, implementation | 50 |
| [Sereja and Intervals](sereja-and-intervals/main.tz) | [367/E](https://codeforces.com/problemset/problem/367/E) | 2700 | combinatorics, dp | 45 |
| [Fox and Perfect Sets](fox-and-perfect-sets/main.tz) | [388/D](https://codeforces.com/problemset/problem/388/D) | 2700 | math | 55 |
| [Stairs and Lines](stairs-and-lines/main.tz) | [498/E](https://codeforces.com/problemset/problem/498/E) | 2700 | dp, matrices | 50 |
| [R3D3’s Summer Adventure](r3d3s-summer-adventure/main.tz) | [717/B](https://codeforces.com/problemset/problem/717/B) | 2700 | dp, greedy | 85 |
| [Uniformly Branched Trees](uniformly-branched-trees/main.tz) | [724/F](https://codeforces.com/problemset/problem/724/F) | 2700 | combinatorics, dp, trees | 52 |
| [Ever-Hungry Krakozyabra](ever-hungry-krakozyabra/main.tz) | [833/C](https://codeforces.com/problemset/problem/833/C) | 2700 | brute force, combinatorics, greedy, math | 82 |
| [Airplane Arrangements](airplane-arrangements/main.tz) | [838/D](https://codeforces.com/problemset/problem/838/D) | 2700 | math, number theory | 65 |
| [Paths](paths/main.tz) | [870/F](https://codeforces.com/problemset/problem/870/F) | 2700 | data structures, number theory | 33 |
| [A Colourful Prospect](a-colourful-prospect/main.tz) | [933/C](https://codeforces.com/problemset/problem/933/C) | 2700 | geometry, graphs | 130 |
| [Fibonacci Suffix](fibonacci-suffix/main.tz) | [1065/G](https://codeforces.com/problemset/problem/1065/G) | 2700 | strings | 186 |
| [Another Meme Problem](another-meme-problem/main.tz) | [1194/G](https://codeforces.com/problemset/problem/1194/G) | 2700 | dp | 22 |
| [You Are Given Some Letters...](you-are-given-some-letters/main.tz) | [1202/F](https://codeforces.com/problemset/problem/1202/F) | 2700 | binary search, implementation, math | 54 |
| [String Counting](string-counting/main.tz) | [1487/G](https://codeforces.com/problemset/problem/1487/G) | 2700 | combinatorics, dp, fft, math | 15 |
| [Chainword](chainword/main.tz) | [1511/F](https://codeforces.com/problemset/problem/1511/F) | 2700 | brute force, data structures, dp, matrices, string suffix structures, strings | 44 |
| [Abnormal Permutation Pairs (hard version)](abnormal-permutation-pairs-hard-version/main.tz) | [1542/E2](https://codeforces.com/problemset/problem/1542/E2) | 2700 | combinatorics, dp, fft, math | 84 |
| [Majority](majority/main.tz) | [1750/F](https://codeforces.com/problemset/problem/1750/F) | 2700 | combinatorics, dp, math, strings | 23 |
| [Bracket Insertion](bracket-insertion/main.tz) | [1781/F](https://codeforces.com/problemset/problem/1781/F) | 2700 | combinatorics, dp, math, trees | 28 |
| [Serval and Brain Power](serval-and-brain-power/main.tz) | [1789/F](https://codeforces.com/problemset/problem/1789/F) | 2700 | bitmasks, brute force, dp, greedy, implementation, strings | 279 |
| [Matrix Rank (Easy Version)](matrix-rank-easy-version/main.tz) | [1916/H1](https://codeforces.com/problemset/problem/1916/H1) | 2700 | brute force, combinatorics, dp, math, matrices | 11 |
| [Matrix Rank (Hard Version)](matrix-rank-hard-version/main.tz) | [1916/H2](https://codeforces.com/problemset/problem/1916/H2) | 2700 | combinatorics, dp, math, matrices, string suffix structures | 5 |
| [Chips on a Line](chips-on-a-line/main.tz) | [1997/F](https://codeforces.com/problemset/problem/1997/F) | 2700 | brute force, combinatorics, dp, greedy, math | 20 |
| [Maxim and Calculator](maxim-and-calculator/main.tz) | [261/E](https://codeforces.com/problemset/problem/261/E) | 2800 | brute force, dp, two pointers | 74 |
| [Yaroslav and Arrangements](yaroslav-and-arrangements/main.tz) | [301/E](https://codeforces.com/problemset/problem/301/E) | 2800 | dp | 28 |
| [Vasya and Polynomial](vasya-and-polynomial/main.tz) | [493/E](https://codeforces.com/problemset/problem/493/E) | 2800 | math | 40 |
| [Singer House](singer-house/main.tz) | [823/E](https://codeforces.com/problemset/problem/823/E) | 2800 | combinatorics, dp, graphs | 59 |
| [Future Failure](future-failure/main.tz) | [838/C](https://codeforces.com/problemset/problem/838/C) | 2800 | dp, games | 21 |
| [Strongly Connected Tournament](strongly-connected-tournament/main.tz) | [913/F](https://codeforces.com/problemset/problem/913/F) | 2800 | dp, graphs, math, probabilities | 26 |
| [Neko Rules the Catniverse (Small Version)](neko-rules-the-catniverse-small-version/main.tz) | [1152/F1](https://codeforces.com/problemset/problem/1152/F1) | 2800 | bitmasks, dp, matrices | 85 |
| [Polygons](polygons/main.tz) | [1208/G](https://codeforces.com/problemset/problem/1208/G) | 2800 | greedy, math, number theory | 48 |
| [Minibuses on Venus (hard version)](minibuses-on-venus-hard-version/main.tz) | [1808/E3](https://codeforces.com/problemset/problem/1808/E3) | 2800 | brute force, combinatorics, dp, math | 95 |
| [Contact](contact/main.tz) | [68/E](https://codeforces.com/problemset/problem/68/E) | 2900 | geometry | 184 |
| [Security System](security-system/main.tz) | [79/E](https://codeforces.com/problemset/problem/79/E) | 2900 | math | 39 |
| [Subsequences Return](subsequences-return/main.tz) | [497/E](https://codeforces.com/problemset/problem/497/E) | 2900 | dp, matrices | 60 |
| [Bears and Juice](bears-and-juice/main.tz) | [643/F](https://codeforces.com/problemset/problem/643/F) | 2900 | dp, math, meet-in-the-middle | 33 |
| [Festival Organization](festival-organization/main.tz) | [717/A](https://codeforces.com/problemset/problem/717/A) | 2900 | combinatorics, math, number theory | 80 |
| [Karen and Neighborhood](karen-and-neighborhood/main.tz) | [815/E](https://codeforces.com/problemset/problem/815/E) | 2900 | binary search, constructive algorithms, implementation | 398 |
| [Shake It!](shake-it/main.tz) | [848/D](https://codeforces.com/problemset/problem/848/D) | 2900 | combinatorics, dp, flows, graphs | 50 |
| [Nephren Runs a Cinema](nephren-runs-a-cinema/main.tz) | [896/D](https://codeforces.com/problemset/problem/896/D) | 2900 | chinese remainder theorem, combinatorics, math, number theory | 56 |
| [A Creative Cutout](a-creative-cutout/main.tz) | [933/D](https://codeforces.com/problemset/problem/933/D) | 2900 | brute force, combinatorics, math | 53 |
| [Bandit Blues](bandit-blues/main.tz) | [960/G](https://codeforces.com/problemset/problem/960/G) | 2900 | combinatorics, dp, fft, math | 74 |
| [Wrap Around](wrap-around/main.tz) | [1038/F](https://codeforces.com/problemset/problem/1038/F) | 2900 | dp, strings | 131 |
| [Take Metro](take-metro/main.tz) | [1056/G](https://codeforces.com/problemset/problem/1056/G) | 2900 | brute force, data structures, graphs | 43 |
| [Strange Function](strange-function/main.tz) | [1310/E](https://codeforces.com/problemset/problem/1310/E) | 2900 | dp | 167 |
| [Lucky Numbers (Easy Version)](lucky-numbers-easy-version/main.tz) | [1428/G1](https://codeforces.com/problemset/problem/1428/G1) | 2900 | dp, greedy | 46 |
| [Ones](ones/main.tz) | [1487/F](https://codeforces.com/problemset/problem/1487/F) | 2900 | dp, greedy, shortest paths | 82 |
| [Mashtali and Hagh Trees](mashtali-and-hagh-trees/main.tz) | [1528/E](https://codeforces.com/problemset/problem/1528/E) | 2900 | combinatorics, dp, trees | 21 |
| [PalindORme](palindorme/main.tz) | [1605/F](https://codeforces.com/problemset/problem/1605/F) | 2900 | combinatorics, dp | 80 |
| [Basis](basis/main.tz) | [1644/F](https://codeforces.com/problemset/problem/1644/F) | 2900 | combinatorics, fft, math, number theory | 17 |
| [Long Binary String](long-binary-string/main.tz) | [1698/G](https://codeforces.com/problemset/problem/1698/G) | 2900 | bitmasks, math, matrices, meet-in-the-middle, number theory | 24 |
| [Graph Coloring (hard version)](graph-coloring-hard-version/main.tz) | [1792/F2](https://codeforces.com/problemset/problem/1792/F2) | 2900 | brute force, combinatorics, divide and conquer, dp, fft, graphs | 17 |
| [Strange Triples](strange-triples/main.tz) | [1796/F](https://codeforces.com/problemset/problem/1796/F) | 2900 | brute force, math, number theory | 40 |
| [Weak Subsequence](weak-subsequence/main.tz) | [135/E](https://codeforces.com/problemset/problem/135/E) | 3000 | combinatorics | 101 |
| [Mr. Kitayuta's Gift](mr-kitayutas-gift/main.tz) | [506/E](https://codeforces.com/problemset/problem/506/E) | 3000 | combinatorics, dp, matrices, strings | 134 |
| [Neko Rules the Catniverse (Large Version)](neko-rules-the-catniverse-large-version/main.tz) | [1152/F2](https://codeforces.com/problemset/problem/1152/F2) | 3000 | bitmasks, dp, matrices | 160 |
| [ZS Shuffles Cards](zs-shuffles-cards/main.tz) | [1392/H](https://codeforces.com/problemset/problem/1392/H) | 3000 | combinatorics, dp, math, probabilities | 25 |
| [Palindromic Hamiltonian Path](palindromic-hamiltonian-path/main.tz) | [1569/F](https://codeforces.com/problemset/problem/1569/F) | 3000 | brute force, dfs and similar, dp, graphs, hashing | 122 |
| [Centroid Probabilities](centroid-probabilities/main.tz) | [1667/E](https://codeforces.com/problemset/problem/1667/E) | 3000 | combinatorics, dp, fft, math | 15 |
| [Jellyfish and Hack](jellyfish-and-hack/main.tz) | [1874/E](https://codeforces.com/problemset/problem/1874/E) | 3000 | dp, math | 102 |
| [Student's Camp](students-camp/main.tz) | [708/E](https://codeforces.com/problemset/problem/708/E) | 3100 | dp, math | 67 |
| [Circles of Waiting](circles-of-waiting/main.tz) | [963/E](https://codeforces.com/problemset/problem/963/E) | 3100 | math | 123 |
| [Parallel Universes (Hard)](parallel-universes-hard/main.tz) | [1184/D2](https://codeforces.com/problemset/problem/1184/D2) | 3100 | math, matrices | 30 |
| [Expected Value Again](expected-value-again/main.tz) | [1205/E](https://codeforces.com/problemset/problem/1205/E) | 3100 | combinatorics, strings | 39 |
| [Marek and Matching (easy version)](marek-and-matching-easy-version/main.tz) | [1210/F1](https://codeforces.com/problemset/problem/1210/F1) | 3100 | brute force, probabilities | 28 |
| [Harry The Potter](harry-the-potter/main.tz) | [1286/F](https://codeforces.com/problemset/problem/1286/F) | 3100 | brute force, constructive algorithms, dp, fft, implementation, math | 89 |
| [Slime and Sequences (Easy Version)](slime-and-sequences-easy-version/main.tz) | [1349/F1](https://codeforces.com/problemset/problem/1349/F1) | 3100 | dp, fft, math | 22 |
| [INOI Final Contests](inoi-final-contests/main.tz) | [1439/D](https://codeforces.com/problemset/problem/1439/D) | 3100 | combinatorics, dp, fft | 28 |
| [Max Correct Set](max-correct-set/main.tz) | [1463/F](https://codeforces.com/problemset/problem/1463/F) | 3100 | bitmasks, dp, math | 203 |
| [2-Coloring](2-coloring/main.tz) | [1503/E](https://codeforces.com/problemset/problem/1503/E) | 3100 | combinatorics, dp, math | 50 |
| [Koxia and Sequence](koxia-and-sequence/main.tz) | [1770/F](https://codeforces.com/problemset/problem/1770/F) | 3100 | bitmasks, combinatorics, dp, math, number theory | 28 |
| [Infinite Game](infinite-game/main.tz) | [1784/E](https://codeforces.com/problemset/problem/1784/E) | 3100 | brute force, combinatorics, dp, games, probabilities | 101 |
| [Unique Strings](unique-strings/main.tz) | [1954/F](https://codeforces.com/problemset/problem/1954/F) | 3100 | combinatorics, dp, math | 86 |
| [Equal Trees](equal-trees/main.tz) | [1958/I](https://codeforces.com/problemset/problem/1958/I) | 3100 | *special, graphs, meet-in-the-middle | 64 |
| [New Year and Binary Tree Paths](new-year-and-binary-tree-paths/main.tz) | [750/G](https://codeforces.com/problemset/problem/750/G) | 3200 | bitmasks, brute force, combinatorics, dp | 44 |
| [PolandBall and Many Other Balls](polandball-and-many-other-balls/main.tz) | [755/G](https://codeforces.com/problemset/problem/755/G) | 3200 | combinatorics, divide and conquer, dp, fft, math, number theory | 10 |
| [Mergesort Strikes Back](mergesort-strikes-back/main.tz) | [1081/G](https://codeforces.com/problemset/problem/1081/G) | 3200 | math, probabilities | 128 |
| [Marek and Matching (hard version)](marek-and-matching-hard-version/main.tz) | [1210/F2](https://codeforces.com/problemset/problem/1210/F2) | 3200 | brute force, probabilities | 27 |
| [Wise Men (Hard Version)](wise-men-hard-version/main.tz) | [1326/F2](https://codeforces.com/problemset/problem/1326/F2) | 3200 | bitmasks, dp, math | 5 |
| [Chests and Keys](chests-and-keys/main.tz) | [1519/F](https://codeforces.com/problemset/problem/1519/F) | 3200 | bitmasks, brute force, dfs and similar, dp, flows | 113 |
| [A Perfect Problem](a-perfect-problem/main.tz) | [1603/E](https://codeforces.com/problemset/problem/1603/E) | 3200 | combinatorics, dp, math | 52 |
| [Game of AI (easy version)](game-of-ai-easy-version/main.tz) | [1704/H1](https://codeforces.com/problemset/problem/1704/H1) | 3200 | combinatorics, constructive algorithms, dp, fft, math | 20 |
| [Transforming Sequence](transforming-sequence/main.tz) | [623/E](https://codeforces.com/problemset/problem/623/E) | 3300 | combinatorics, dp, fft, math | 154 |
| [Permutation Concatenation](permutation-concatenation/main.tz) | [1266/G](https://codeforces.com/problemset/problem/1266/G) | 3300 | string suffix structures | 18 |
| [Finding satisfactory solutions](finding-satisfactory-solutions/main.tz) | [1466/H](https://codeforces.com/problemset/problem/1466/H) | 3300 | combinatorics, dp, graphs, greedy, math | 74 |
| [AmShZ Farm](amshz-farm/main.tz) | [1528/F](https://codeforces.com/problemset/problem/1528/F) | 3300 | combinatorics, fft, math | 21 |
| [Problems for Codeforces](problems-for-codeforces/main.tz) | [1580/F](https://codeforces.com/problemset/problem/1580/F) | 3300 | combinatorics, fft, math | 45 |
| [Don't Exceed](dont-exceed/main.tz) | [913/H](https://codeforces.com/problemset/problem/913/H) | 3400 | math, probabilities | 120 |
| [Ember and Storm's Tree Game](ember-and-storms-tree-game/main.tz) | [914/H](https://codeforces.com/problemset/problem/914/H) | 3400 | combinatorics, dp, games, trees | 108 |
| [Zero-XOR Array](zero-xor-array/main.tz) | [1431/J](https://codeforces.com/problemset/problem/1431/J) | 3400 | *special, dp | 131 |
| [Two Sorts](two-sorts/main.tz) | [1601/F](https://codeforces.com/problemset/problem/1601/F) | 3400 | binary search, dfs and similar, math, meet-in-the-middle | 121 |
| [Minimums or Medians](minimums-or-medians/main.tz) | [1784/F](https://codeforces.com/problemset/problem/1784/F) | 3400 | - | 95 |
| [Making Shapes](making-shapes/main.tz) | [1290/F](https://codeforces.com/problemset/problem/1290/F) | 3500 | dp | 42 |
| [Nora's Toy Boxes](noras-toy-boxes/main.tz) | [1292/F](https://codeforces.com/problemset/problem/1292/F) | 3500 | bitmasks, combinatorics, dp | 50 |
| [Slime and Sequences (Hard Version)](slime-and-sequences-hard-version/main.tz) | [1349/F2](https://codeforces.com/problemset/problem/1349/F2) | 3500 | dp, fft, math | 22 |
| [Nezzar and Chocolate Bars](nezzar-and-chocolate-bars/main.tz) | [1477/F](https://codeforces.com/problemset/problem/1477/F) | 3500 | combinatorics, fft, math, probabilities | 173 |
| [Three Minimums](three-minimums/main.tz) | [1654/H](https://codeforces.com/problemset/problem/1654/H) | 3500 | combinatorics, constructive algorithms, divide and conquer, dp, fft, math | 25 |
| [Koishi's Unconscious Permutation](koishis-unconscious-permutation/main.tz) | [1687/F](https://codeforces.com/problemset/problem/1687/F) | 3500 | fft, math | 38 |
| [Game of AI (hard version)](game-of-ai-hard-version/main.tz) | [1704/H2](https://codeforces.com/problemset/problem/1704/H2) | 3500 | combinatorics, fft, math | 3 |
| [Mark and Spaceship](mark-and-spaceship/main.tz) | [1854/F](https://codeforces.com/problemset/problem/1854/F) | 3500 | brute force, dp | 18 |
