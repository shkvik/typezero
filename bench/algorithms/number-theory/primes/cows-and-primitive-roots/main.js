import { readInt } from "../../../shared/shared.js";

const size = readInt() - 1;

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let roots = 0;

  for (let number = 1; number <= size; number++) {
    if (common(number, size) === 1) {
      roots++;
    }
  }

  console.log(roots);
}

main();
