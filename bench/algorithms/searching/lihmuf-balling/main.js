import { readPair } from "../../shared/shared.js";

const [boxes, most] = readPair();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function balls(step) {
  const shared = Math.max(1, common(step, boxes));
  let sum = shared > 1 ? boxes : 0;

  if (step <= 1) {
    return 0;
  }

  for (let round = 0; round < Math.trunc(step / shared); round++) {
    const from = Math.trunc((round * boxes) / (step - 1)) + 1;
    const to = Math.trunc(((round + 1) * boxes - 1) / step);

    if (from <= to) {
      const count = to - from + 1;

      sum +=
        Math.trunc(((from + to) * count) / 2) * step - round * boxes * count;
    }
  }

  return sum;
}

function main() {
  let best = 1;
  let largest = balls(1);

  for (let step = 2; step <= most; step++) {
    const own = balls(step);

    if (own > largest) {
      largest = own;
      best = step;
    }
  }

  console.log(best);
}

main();
