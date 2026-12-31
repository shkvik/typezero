import { readInt } from "../../shared/shared.js";

const number = readInt();

function main() {
  let best = 1;

  for (let size = 1; size <= 10; size++) {
    const divisor = ((1 << size) - 1) * (1 << (size - 1));

    if (divisor > 0 && number % divisor === 0) {
      best = divisor;
    }
  }

  console.log(best);
}

main();
