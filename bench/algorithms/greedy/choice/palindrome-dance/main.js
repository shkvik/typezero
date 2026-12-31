import { readInts, readTriple } from "../../../shared/shared.js";

const [count, white, black] = readTriple();
const suits = readInts();

function main() {
  let cost = 0;
  let isPossible = true;

  for (let left = 0; 2 * left < count; left++) {
    const right = count - 1 - left;
    const one = suits[left];
    const other = suits[right];

    if (one !== 2 && other !== 2) {
      isPossible &&= one === other;
    } else if (one === 2 && other === 2) {
      cost += Math.min(white, black) * (left === right ? 1 : 2);
    } else {
      cost += Math.min(one, other) === 0 ? white : black;
    }
  }

  console.log(isPossible ? cost : -1);
}

main();
