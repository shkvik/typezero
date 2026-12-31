import { minBig, readBigPair } from "../../../shared/shared.js";

const [a, b] = readBigPair();

function main() {
  let digit = 1n;

  for (let factor = a + 1n; factor <= minBig(b, a + 10n); factor++) {
    digit = (digit * (factor % 10n)) % 10n;
  }

  console.log(String(digit));
}

main();
