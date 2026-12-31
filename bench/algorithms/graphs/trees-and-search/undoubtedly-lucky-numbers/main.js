import { readInt } from "../../../shared/shared.js";

const limit = readInt();
const lucky = new Set();

function collect(value, first, second) {
  if (value > limit || (value !== 0 && lucky.has(value) && first === second)) {
    return;
  }
  if (value !== 0) {
    lucky.add(value);
  }

  for (const digit of [first, second]) {
    const next = value * 10 + digit;

    if (next !== 0 && next !== value) {
      collect(next, first, second);
    }
  }
}

for (let first = 0; first <= 9; first++) {
  for (let second = first + 1; second <= 9; second++) {
    collect(0, first, second);
  }
}

console.log(lucky.size);
