import { readTriple } from "../../../shared/shared.js";

function fastest(length, letter, copy) {
  const best = [0, letter];

  for (let size = 2; size <= length; size++) {
    const half = best[Math.trunc((size + 1) / 2)] ?? 0;
    const doubled = half + copy + (size % 2) * letter;

    best.push(Math.min((best[size - 1] ?? 0) + letter, doubled));
  }

  return best[length] ?? 0;
}

const [length, letter, copy] = readTriple();

console.log(fastest(length, letter, copy));
