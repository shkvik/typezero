import { readInt } from "../../../shared/shared.js";

const kSize = 1000000;

class Sieve {
  constructor() {
    this.isComposite = new Array(kSize).fill(false);

    for (let prime = 2; prime * prime < kSize; prime++) {
      if (this.isComposite[prime] === true) {
        continue;
      }

      for (let place = prime * prime; place < this.isComposite.length;) {
        if (place >= 0) {
          this.isComposite[place] = true;
        }

        place += prime;
      }
    }
  }

  isPrime(value) {
    return value > 1 && this.isComposite[value] === false;
  }
}

function* emirps(sieve) {
  for (let value = 2; value < kSize; value++) {
    if (!sieve.isPrime(value)) {
      continue;
    }

    const text = String(value).split("").reverse().join("");
    const reversed = Number(text);

    if (reversed !== value && sieve.isPrime(reversed)) {
      yield value;
    }
  }
}

function emirpAt(place) {
  const sieve = new Sieve();
  let left = place;

  for (const value of emirps(sieve)) {
    left--;

    if (left === 0) {
      return value;
    }
  }

  return -1;
}

console.log(emirpAt(readInt()));
