import { readInts, readPair } from "../../shared/shared.js";

const [, modulo] = readPair();
const numbers = readInts();
const half = Math.trunc(numbers.length / 2);

function sumsOf(list) {
  const sums = [0];

  for (const number of list) {
    const count = sums.length;

    for (let index = 0; index < count && modulo > 0; index++) {
      sums.push((sums[index] + number) % modulo);
    }
  }

  return sums;
}

const first = sumsOf(numbers.slice(0, half)).sort((a, b) => a - b);
const second = sumsOf(numbers.slice(half)).sort((a, b) => a - b);

function main() {
  let best = first[first.length - 1] + second[second.length - 1] - modulo;
  let place = second.length - 1;

  for (const own of first) {
    while (place > 0 && own + second[place] >= modulo) {
      place--;
    }

    if (own + second[place] < modulo) {
      best = Math.max(best, own + second[place]);
    }
  }

  console.log(best);
}

main();
