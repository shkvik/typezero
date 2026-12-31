import { readPair } from "../../../shared/shared.js";

const [product, base] = readPair();

function main() {
  let best = product * base + 1;

  for (let rest = 1; rest < base; rest++) {
    if (product % rest === 0) {
      best = Math.min(best, Math.trunc(product / rest) * base + rest);
    }
  }

  console.log(best);
}

main();
