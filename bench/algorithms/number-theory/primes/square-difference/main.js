import { readInt, readPair } from "../../../shared/shared.js";

const tests = readInt();

function isPrime(value) {
  for (let factor = 2; factor * factor <= value; factor++) {
    if (value % factor === 0) {
      return false;
    }
  }

  return true;
}

for (let test = 0; test < tests; test++) {
  const [a, b] = readPair();

  console.log(a - b === 1 && isPrime(a + b) ? "YES" : "NO");
}
