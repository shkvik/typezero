import { readInt } from "../../../shared/shared.js";

function pairFor(hash) {
  const product = hash - 1;

  for (let x = 1; x * x < product; x++) {
    if (product % x !== 0) {
      continue;
    }

    const rest = Math.trunc(product / x) - x - 1;

    if (rest > 0 && rest % 2 === 0) {
      return [x, Math.trunc(rest / 2)];
    }
  }

  return undefined;
}

const pair = pairFor(readInt());

console.log(pair?.join(" ") ?? "NO");
