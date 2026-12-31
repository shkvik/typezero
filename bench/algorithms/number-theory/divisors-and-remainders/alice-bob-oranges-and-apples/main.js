import { readBigPair } from "../../../shared/shared.js";

const [oranges, apples] = readBigPair();

function common(a, b) {
  return b === 0n ? a : common(b, a % b);
}

if (common(oranges, apples) !== 1n) {
  console.log("Impossible");
} else {
  let first = oranges;
  let second = apples;
  let cards = "";

  while (first !== second && first > 0n && second > 0n) {
    if (first > second) {
      const count = (first - 1n) / second;

      cards += `${count}A`;
      first -= count * second;
    } else {
      const count = (second - 1n) / first;

      cards += `${count}B`;
      second -= count * first;
    }
  }

  console.log(String(cards));
}
