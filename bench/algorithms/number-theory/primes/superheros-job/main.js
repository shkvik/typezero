import { readInt } from "../../../shared/shared.js";

const goal = readInt();
const divisors = [];

for (let divisor = 1; divisor * divisor <= goal; divisor++) {
  if (goal % divisor === 0) {
    divisors.push(divisor);

    if (divisor * divisor !== goal) {
      divisors.push(Math.trunc(goal / divisor));
    }
  }
}

divisors.sort((a, b) => a - b);

const marks = new Array(1000001).fill(1);
const primes = [];

for (let number = 2; number <= 1000000; number++) {
  if (marks[number] === 1) {
    primes.push(number);

    for (let other = number * number; other <= 1000000; other += number) {
      marks[other] = 0;
    }
  }
}

function baseOf(value) {
  for (const prime of primes) {
    if (prime * prime > value) {
      break;
    }

    if (value % prime === 0) {
      let rest = value;

      while (rest % prime === 0) {
        rest = Math.trunc(rest / prime);
      }

      return rest === 1 ? prime : 0;
    }
  }

  return value;
}

const groups = new Map();

for (const divisor of divisors) {
  if (divisor > 2) {
    const base = baseOf(divisor - 1);

    if (base > 0) {
      if (!groups.has(base)) {
        groups.set(base, []);
      }

      groups.get(base)?.push(divisor);
    }
  }
}

const places = new Map(divisors.map((divisor, index) => [divisor, index]));
const ways = new Array(divisors.length).fill(0);

ways[0] = 1;

for (const [, list] of groups) {
  for (let index = divisors.length - 1; index >= 0; index--) {
    const divisor = divisors[index];
    let sum = 0;

    for (const own of list) {
      if (own > 0 && divisor % own === 0) {
        sum += ways[places.get(Math.trunc(divisor / own)) ?? -1];
      }
    }

    ways[index] += sum;
  }
}

console.log(goal === 1 ? 1 : ways[divisors.length - 1]);
