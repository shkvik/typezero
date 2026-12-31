import { readText } from "../../../shared/shared.js";

const kGood = {
  0: 2,
  1: 7,
  2: 2,
  3: 3,
  4: 3,
  5: 4,
  6: 2,
  7: 5,
  8: 1,
  9: 2,
};

const good = readText()
  .split("")
  .map((digit) => kGood[digit] ?? 0)
  .reduce((total, count) => total * count, 1);

console.log(good);
