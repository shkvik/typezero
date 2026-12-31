import { readTriple } from "../../../shared/shared.js";

function isPrime(value) {
  for (let divisor = 2; divisor * divisor <= value; divisor++) {
    if (value % divisor === 0) {
      return false;
    }
  }

  return value > 1;
}

function countUpTo(limit, factor) {
  if (factor > limit || !isPrime(factor) || factor === 0) {
    return 0;
  }

  const rest = Math.trunc(limit / factor);
  let count = rest;

  for (let smaller = 2; smaller < Math.min(factor, rest + 1); smaller++) {
    count -= countUpTo(rest, smaller);
  }

  return count;
}

const [from, to, factor] = readTriple();

console.log(countUpTo(to, factor) - countUpTo(from - 1, factor));
