import { readTriple } from "../../../shared/shared.js";

const [first, second, index] = readTriple();

function main() {
  let now = first;
  let next = second;

  for (let step = 0; step < index; step++) {
    const sum = now + next;

    now = next;
    next = sum;
  }

  console.log(now);
}

main();
