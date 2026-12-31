import { readPair } from "../../../shared/shared.js";

const [base, mass] = readPair();

function main() {
  let left = mass;
  let isPossible = true;

  while (left > 0 && isPossible && base > 0) {
    const rest = left % base;

    if (rest <= 1) {
      left = Math.trunc(left / base);
    } else if (rest === base - 1) {
      left = Math.trunc(left / base) + 1;
    } else {
      isPossible = false;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
