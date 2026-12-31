import { Table, readPair } from "../../../shared/shared.js";

const kDigits = "0123456789abcdef";
const kMost = 4000000000;
const [wanted, most] = readPair();
const choose = new Table(20, 20, 0);

for (let row = 0; row < 20; row++) {
  choose.set(row, 0, 1);

  for (let taken = 1; taken <= row; taken++) {
    choose.set(
      row,
      taken,
      choose.get(row - 1, taken - 1) + choose.get(row - 1, taken),
    );
  }
}

const left = new Array(16).fill(most);

function count(length) {
  let ways = new Array(length + 1).fill(0);

  ways[0] = 1;

  for (const room of left) {
    const next = new Array(length + 1).fill(0);

    for (const [used, own] of ways.entries()) {
      for (let added = 0; added <= room && used + added <= length; added++) {
        const sum = own * choose.get(length - used, added);

        next[used + added] = Math.min(
          kMost,
          next[used + added] + Math.min(kMost, sum),
        );
      }
    }

    ways = next;
  }

  return ways[length];
}

function main() {
  let rank = wanted;
  let length = 1;

  while (true) {
    left[1] += -1;

    const own = 15 * count(length - 1);

    left[1] += 1;

    if (own >= rank) {
      break;
    }

    rank -= own;
    length++;
  }

  let answer = "";

  for (let place = 0; place < length; place++) {
    for (let digit = place === 0 ? 1 : 0; digit < 16; digit++) {
      if (left[digit] === 0) {
        continue;
      }

      left[digit] += -1;

      const own = count(length - place - 1);

      if (own >= rank) {
        answer += kDigits.at(digit) ?? "";
        break;
      }

      rank -= own;
      left[digit] += 1;
    }
  }

  console.log(answer);
}

main();
