import { readPair } from "../../shared/shared.js";

const isPrime = (value) => {
  for (let divisor = 2; divisor * divisor <= value; divisor++) {
    if (value % divisor === 0) {
      return false;
    }
  }

  return value > 1;
};

function nextPrime(value) {
  let next = value + 1;

  while (!isPrime(next)) {
    next++;
  }

  return next;
}

const [first, second] = readPair();

console.log(nextPrime(first) === second ? "YES" : "NO");
