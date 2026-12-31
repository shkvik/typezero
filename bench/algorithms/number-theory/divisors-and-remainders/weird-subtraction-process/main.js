import { readBigPair } from "../../../shared/shared.js";

function main() {
  let [a, b] = readBigPair();

  while (a > 0n && b > 0n) {
    if (a >= 2n * b) {
      a %= 2n * b;
    } else if (b >= 2n * a) {
      b %= 2n * a;
    } else {
      break;
    }
  }

  console.log(`${a} ${b}`);
}

main();
