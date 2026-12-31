import { readPair } from "../../../shared/shared.js";

const [number, zeroes] = readPair();
function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let unit = 1;

  for (let index = 0; index < zeroes; index++) {
    unit *= 10;
  }

  console.log(Math.trunc(number / Math.max(1, common(number, unit))) * unit);
}

main();
