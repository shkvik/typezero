import { readInts, readPair } from "../../../shared/shared.js";

const [rows] = readPair();
const groups = readInts();

function canSeat() {
  let fours = rows;
  let twos = 2 * rows;
  let ones = 0;
  let pairs = 0;
  let singles = 0;

  for (const group of groups) {
    let left = group;

    while (left >= 3) {
      if (fours > 0) {
        fours--;
        left -= 4;
      } else if (twos > 0) {
        twos--;
        left -= 2;
      } else {
        return false;
      }
    }

    pairs += left === 2 ? 1 : 0;
    singles += left === 1 ? 1 : 0;
  }

  while (pairs > 0) {
    pairs--;

    if (twos > 0) {
      twos--;
    } else if (fours > 0) {
      fours--;
      ones++;
    } else {
      singles += 2;
    }
  }

  return singles <= ones + twos + 2 * fours;
}

console.log(canSeat() ? "YES" : "NO");
