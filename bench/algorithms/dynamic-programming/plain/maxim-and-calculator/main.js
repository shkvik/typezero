import { readTriple } from "../../../shared/shared.js";

function smooth(largest, most) {
  let numbers = [1];

  for (let factor = 2; factor <= largest; factor++) {
    let isPrime = true;

    for (let divisor = 2; divisor * divisor <= factor; divisor++) {
      if (factor % divisor === 0) {
        isPrime = false;
      }
    }

    if (!isPrime) {
      continue;
    }

    const merged = [];
    let place = 0;
    let source = 0;

    while (true) {
      const own = place < numbers.length ? numbers[place] : most + 1;
      const next = source < merged.length ? merged[source] * factor : most + 1;
      const smaller = Math.min(own, next);

      if (smaller > most) {
        break;
      }

      if (own < next) {
        place++;
      } else {
        source++;
      }

      merged.push(smaller);
    }

    numbers = merged;
  }

  return numbers;
}

const [low, high, moves] = readTriple();
const numbers = smooth(moves, high);
const steps = new Array(numbers.length).fill(1000);
const isGood = new Array(numbers.length).fill(0);

steps[0] = 0;

for (let factor = 2; factor <= moves; factor++) {
  let source = 0;

  for (const [index, number] of numbers.entries()) {
    while (numbers[source] * factor < number) {
      source++;
    }

    if (numbers[source] * factor === number) {
      const count = steps[source] + 1;

      if (count < steps[index]) {
        steps[index] = count;
      }

      if (steps[index] + factor <= moves) {
        isGood[index] = 1;
      }
    }
  }
}

function main() {
  let total = 0;

  for (const [index, number] of numbers.entries()) {
    if (number >= low && isGood[index] === 1) {
      total++;
    }
  }

  console.log(total);
}

main();
