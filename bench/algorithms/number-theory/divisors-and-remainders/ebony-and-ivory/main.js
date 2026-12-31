import { readTriple } from "../../../shared/shared.js";

const [a, b, c] = readTriple();

function main() {
  let isPossible = false;

  for (let shots = 0; shots * a <= c; shots++) {
    if (b > 0 && (c - shots * a) % b === 0) {
      isPossible = true;
    }
  }

  console.log(isPossible ? "Yes" : "No");
}

main();
