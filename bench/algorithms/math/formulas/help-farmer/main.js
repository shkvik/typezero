import { readInt } from "../../../shared/shared.js";

const left = readInt();
const stolen = [];

for (let first = 1; first * first * first <= left; first++) {
  if (left % first !== 0) {
    continue;
  }

  const rest = Math.trunc(left / first);

  for (let second = first; second * second <= rest; second++) {
    if (rest % second !== 0) {
      continue;
    }

    const sides = [first, second, Math.trunc(rest / second)];

    for (const high of sides) {
      const base = high === 0 ? 0 : Math.trunc(left / high);
      const others = sides.reduce((sum, side) => sum + side, 0) - high;

      stolen.push((high + 1) * (base + 2 * others + 4) - left);
    }
  }
}

stolen.sort((a, b) => a - b);
console.log(stolen.at(0) ?? 0, stolen.at(-1) ?? 0);
