import { multiply, readTriple } from "../../../shared/shared.js";

const [first, second, modulo] = readTriple();

function winner() {
  if (modulo <= 0) {
    return "2";
  }

  for (let start = 1; start <= Math.min(first, modulo); start++) {
    const rest = multiply(start, 1000000000, modulo);

    if ((modulo - rest) % modulo > second) {
      return `1 ${String(start).padStart(9, "0")}`;
    }
  }

  return "2";
}

console.log(winner());
