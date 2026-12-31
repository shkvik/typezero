import { readInt } from "../../shared/shared.js";

const sum = readInt();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let over = Math.trunc((sum - 1) / 2);

  while (common(over, sum - over) !== 1) {
    over--;
  }

  console.log(`${over} ${sum - over}`);
}

main();
