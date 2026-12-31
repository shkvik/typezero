import { readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, c = 1, extra = 0] = readInts();

function broken(large, first, second) {
  let ways = 0;

  for (let added = 0; added <= extra; added++) {
    const rest = Math.min(large + added - first - second, extra - added);

    if (rest >= 0) {
      ways += Math.trunc(((rest + 1) * (rest + 2)) / 2);
    }
  }

  return ways;
}

const all = Math.trunc(
  (Math.trunc(((extra + 1) * (extra + 2)) / 2) * (extra + 3)) / 3,
);

console.log(all - broken(a, b, c) - broken(b, a, c) - broken(c, a, b));
