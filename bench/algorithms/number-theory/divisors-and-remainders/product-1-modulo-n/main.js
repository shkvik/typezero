import { readInt } from "../../../shared/shared.js";

const size = readInt();
const numbers = [];
function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let product = 1;

  for (let number = 1; number < size; number++) {
    if (common(number, size) === 1) {
      numbers.push(number);
      product = (product * number) % size;
    }
  }

  const kept = numbers.filter((number) => product === 1 || number !== product);

  console.log(kept.length);
  console.log(kept.join(" "));
}

main();
