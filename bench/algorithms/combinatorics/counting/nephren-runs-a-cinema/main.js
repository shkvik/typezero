import { maxBig, minBig, readBigInts } from "../../../shared/shared.js";

const input = readBigInts();
const count = input[0n] ?? 0;
const modulo = maxBig(1n, input[1n] ?? 0);
const low = input[2n] ?? 0;
const high = input[3n] ?? 0;

function inverse(value) {
  let [a, b] = [value, modulo];
  let [x, y] = [1n, 0n];

  while (b !== 0n) {
    const share = a / b;
    const rest = a - share * b;
    const next = x - share * y;

    a = b;
    b = rest;
    x = y;
    y = next;
  }

  return ((x % modulo) + modulo) % modulo;
}

class Binomials {
  constructor() {
    this.primes = [];
    this.direct = [1n % modulo];
    this.turned = [1n % modulo];

    let left = modulo;

    for (let factor = 2n; factor * factor <= left; factor++) {
      if (left % factor === 0n) {
        this.include(factor);
      }

      while (left % factor === 0n) {
        left /= factor;
      }
    }

    if (left > 1n) {
      this.include(left);
    }

    for (let number = 1n; number <= count; number++) {
      const rest = this.reduced(number);

      this.direct.push(
        ((this.direct[number - 1n] ?? 0) * (rest % modulo)) % modulo,
      );
    }

    let last = inverse(this.direct[count] ?? 0);

    for (let number = count; number > 0n; number--) {
      this.turned.push(last);

      let rest = number;

      for (const prime of this.primes) {
        while (prime.value > 1n && rest % prime.value === 0n) {
          rest /= prime.value;
        }
      }

      last = (last * (rest % modulo)) % modulo;
    }

    this.turned.push(1n % modulo);
    this.turned.splice(0, 1);
    this.turned.reverse();
  }

  choose(all, taken) {
    if (taken < 0n || taken > all) {
      return 0n;
    }

    const rest = all - taken;
    let result = ((this.direct[all] ?? 0) * (this.turned[taken] ?? 0)) % modulo;

    result = (result * (this.turned[rest] ?? 0)) % modulo;

    for (const prime of this.primes) {
      const exponents = prime.exponents;
      const own =
        (exponents[all] ?? 0) -
        (exponents[taken] ?? 0) -
        (exponents[rest] ?? 0);

      result = (result * (prime.powers[own] ?? 0)) % modulo;
    }

    return result;
  }

  include(value) {
    const powers = [1n % modulo];

    for (let index = 1n; index <= count; index++) {
      powers.push(((powers[index - 1n] ?? 0) * value) % modulo);
    }

    this.primes.push({ value, powers, exponents: [0n] });
  }

  reduced(number) {
    let rest = number;

    for (const prime of this.primes) {
      let times = prime.exponents[number - 1n] ?? 0;

      while (prime.value > 1n && rest % prime.value === 0n) {
        rest /= prime.value;
        times++;
      }

      prime.exponents.push(times);
    }

    return rest;
  }
}

const binomials = new Binomials();

function main() {
  let answer = 0n;

  for (let paying = 0n; paying <= count; paying++) {
    const from = low + ((paying - low) & 1n);
    const to = minBig(high, paying) - ((minBig(high, paying) - paying) & 1n);

    if (from <= to) {
      const first = binomials.choose(paying, (paying - from) / 2n);
      const second = binomials.choose(paying, (paying - to) / 2n - 1n);
      const ways = (first - second + modulo) % modulo;

      answer = (answer + binomials.choose(count, paying) * ways) % modulo;
    }
  }

  console.log(String(answer % modulo));
}

main();
