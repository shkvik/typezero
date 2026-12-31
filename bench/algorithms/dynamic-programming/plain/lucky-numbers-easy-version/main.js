import { readInt, readInts } from "../../../shared/shared.js";

const kNever = -1000000000000000000;

function fortune(value, prices) {
  let left = value;
  let total = 0;

  for (const price of prices) {
    const digit = left % 10;

    if (digit % 3 === 0) {
      total += Math.trunc(digit / 3) * price;
    }

    left = Math.trunc(left / 10);
  }

  return total;
}

function solve(count, sum, prices) {
  const best = new Array(sum + 1).fill(kNever);
  let weight = 3;

  best[0] = 0;

  for (const price of prices) {
    let left = Math.min(3 * (count - 1), Math.trunc(sum / weight));

    for (let taken = 1; left > 0; taken *= 2) {
      const items = Math.min(taken, left);
      const step = items * weight;

      for (let place = sum; place >= step; place--) {
        const next = best[place - step] + items * price;

        if (next > best[place]) {
          best[place] = next;
        }
      }

      left -= items;
    }

    weight *= 10;
  }

  return best.reduce(
    (most, value, place) =>
      Math.max(most, value + fortune(sum - place, prices)),
    0,
  );
}

const count = readInt();
const prices = readInts();

readInt();
console.log(solve(count, readInt(), prices));
