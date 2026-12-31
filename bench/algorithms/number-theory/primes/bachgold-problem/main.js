import { readInt } from "../../../shared/shared.js";

const number = readInt();
const count = Math.trunc(number / 2);
const primes = new Array(count).fill(2);

if (number % 2 === 1) {
  primes[count - 1] = 3;
}

console.log(count);
console.log(primes.join(" "));
