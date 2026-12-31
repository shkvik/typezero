import { readPair } from "../../../shared/shared.js";

function totient(value) {
  let left = value;
  let result = value;

  for (let prime = 2; prime * prime <= left; prime++) {
    if (left % prime !== 0) {
      continue;
    }

    result -= Math.trunc(result / prime);

    while (left % prime === 0) {
      left = Math.trunc(left / prime);
    }
  }

  return left > 1 ? result - Math.trunc(result / left) : result;
}

function composed(value, times) {
  let result = value;

  for (let step = 0; step < Math.trunc((times + 1) / 2) && result > 1; step++) {
    result = totient(result);
  }

  return result % 1000000007;
}

const [value, times] = readPair();

console.log(composed(value, times));
