import { readTriple } from "../../../shared/shared.js";

const [from, to, needed] = readTriple();
const marks = new Array(to + 1).fill(1);
const sums = [0, 0];

for (let number = 2; number <= to; number++) {
  sums.push(sums[number - 1] + marks[number]);

  if (marks[number] === 1) {
    for (let other = number * number; other <= to; other += number) {
      marks[other] = 0;
    }
  }
}

function isEnough(length) {
  for (let start = from; start + length - 1 <= to; start++) {
    if (sums[start + length - 1] - sums[start - 1] < needed) {
      return false;
    }
  }

  return true;
}

function main() {
  let low = 0;
  let high = to - from + 2;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);

    if (isEnough(middle)) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high > to - from + 1 ? -1 : high);
}

main();
