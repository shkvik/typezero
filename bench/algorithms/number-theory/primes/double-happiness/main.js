import { readPair } from "../../../shared/shared.js";

const [low, high] = readPair();
const kBlock = 1 << 18;

function smallPrimes(limit) {
  const primes = [];

  for (let number = 3; number * number <= limit; number += 2) {
    if (
      primes.every(
        (prime) => prime * prime > number || number % Math.max(1, prime) !== 0,
      )
    ) {
      primes.push(number);
    }
  }

  return primes;
}

const primes = smallPrimes(high);
const nexts = primes.map((prime) => Math.trunc((prime * prime - 1) / 4));
const from = Math.max(1, Math.trunc((low + 2) / 4));
const to = Math.trunc((high - 1) / 4);

function main() {
  let days = low <= 2 && high >= 2 ? 1 : 0;

  for (let block = 0; block <= to; block += kBlock) {
    const composite = new Array(kBlock).fill(false);

    for (const [index, given] of primes.entries()) {
      const prime = Math.max(1, given);
      let place = nexts[index] - block;

      if (place < 0) {
        continue;
      }

      while (place >= 0 && place < composite.length) {
        composite[place] = true;
        place += prime;
      }

      nexts[index] = place + block;
    }

    const first = Math.max(0, from - block);
    const last = Math.min(kBlock - 1, to - block);

    for (let place = first; place <= last; place++) {
      if (!(composite[place] ?? true)) {
        days++;
      }
    }
  }

  console.log(days);
}

main();
