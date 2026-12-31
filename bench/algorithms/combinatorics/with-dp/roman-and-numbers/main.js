import { Table, readWords } from "../../../shared/shared.js";

const [number = "", divisor = ""] = readWords();
const counts = new Array(10).fill(0);

for (const digit of number) {
  counts["0123456789".indexOf(digit)] += 1;
}

function close(modulo) {
  const steps = [];
  let states = 1;

  for (const count of counts) {
    steps.push(states);
    states *= count + 1;
  }

  const ways = new Table(states, modulo, 0);

  if (modulo <= 0) {
    return 0;
  }

  ways.set(0, 0, 1);

  for (let state = 0; state < states; state++) {
    for (const [digit, count] of counts.entries()) {
      const step = steps[digit];

      if (step <= 0 || Math.trunc(state / step) % (count + 1) === count) {
        continue;
      }

      if (state === 0 && digit === 0) {
        continue;
      }

      for (let rest = 0; rest < modulo; rest++) {
        const now = ways.get(state, rest);

        if (now > 0) {
          ways.add(state + step, (rest * 10 + digit) % modulo, now);
        }
      }
    }
  }

  return ways.get(states - 1, 0);
}

console.log(close(Number(divisor)));
