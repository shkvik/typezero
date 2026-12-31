import { readBigTriple } from "../../../shared/shared.js";

const [size, sum, whole] = readBigTriple();

function main() {
  let answer = 0n;

  if (size % 2n === 1n) {
    for (let bit = 0n; bit < 20n; bit++) {
      const own = 1n << bit;

      if ((whole & own) === 0n || sum < own) {
        continue;
      }

      const rest = whole ^ own;
      const taken = sum - own;
      let parity = 0n;

      for (
        let part = rest;
        part >= 0n;
        part = part === 0n ? -1n : (part - 1n) & rest
      ) {
        const all = size * (part | own) - own;

        if ((taken & ~all) === 0n) {
          parity ^= 1n;
        }
      }

      answer |= parity * own;
    }
  }

  console.log(String(answer));
}

main();
