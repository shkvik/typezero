import { readBigPair } from "../../../shared/shared.js";

const [length, start] = readBigPair();

function operations(goal) {
  const seen = new Set([start]);
  let level = [start];
  let steps = 0n;

  while (BigInt(level.length) > 0n) {
    const next = [];

    for (const number of level) {
      if (number >= goal) {
        return steps;
      }

      let mask = 0n;

      for (let rest = number; rest > 0n; rest /= 10n) {
        mask |= 1n << (rest % 10n);
      }

      for (let digit = 2n; digit <= 9n; digit++) {
        const product = number * digit;

        if (((mask >> digit) & 1n) === 1n && !seen.has(product)) {
          seen.add(product);
          next.push(product);
        }
      }
    }

    level = next;
    steps++;
  }

  return -1n;
}

function main() {
  let goal = 1n;

  for (let index = 1n; index < length; index++) {
    goal *= 10n;
  }

  console.log(String(operations(goal)));
}

main();
