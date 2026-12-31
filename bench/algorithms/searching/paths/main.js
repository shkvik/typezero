import { readInt } from "../../shared/shared.js";

const size = readInt();
const smallest = new Array(size + 1).fill(0);
const totient = new Array(size + 1).fill(0);
const primes = [];
const counts = new Array(size + 1).fill(0);

function main() {
  let near = 0;
  let linked = 0;

  for (let number = 2; number <= size; number++) {
    if (smallest[number] === 0) {
      smallest[number] = number;
      totient[number] = number - 1;
      primes.push(number);
    }

    const own = smallest[number];

    for (const prime of primes) {
      const product = prime * number;

      if (prime > own || product > size) {
        break;
      }

      smallest[product] = prime;
      totient[product] = totient[number] * (prime === own ? prime : prime - 1);
    }

    near += number - 1 - totient[number];

    if (own !== number || 2 * number <= size) {
      counts[own] += 1;
      linked++;
    }
  }

  const sums = [0];

  for (let number = 1; number <= size; number++) {
    sums.push(sums[number - 1] + counts[number]);
  }

  let close = 0;

  for (let prime = 2; prime <= size; prime++) {
    close += counts[prime] * sums[Math.trunc(size / prime)];

    if (prime * prime <= size) {
      close -= counts[prime];
    }
  }

  close = Math.trunc(close / 2);

  const pairs = Math.trunc((linked * (linked - 1)) / 2);

  console.log(near + 2 * (close - near) + 3 * (pairs - close));
}

main();
