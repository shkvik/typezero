import { maxBig, readBigPair } from "../../../shared/shared.js";

const [rooms, factor] = readBigPair();

function product(a, b, modulo) {
  if (modulo <= 0n) {
    return 0n;
  }

  let result = 0n;

  for (const shift of [45n, 30n, 15n, 0n]) {
    result = (result * 32768n + a * ((b >> shift) & 32767n)) % modulo;
  }

  return result;
}

function raised(base, exponent, modulo) {
  if (modulo <= 0n) {
    return 0n;
  }

  let result = 1n % modulo;
  let square = base % modulo;

  for (let left = exponent; left > 0n; left /= 2n) {
    if (left % 2n === 1n) {
      result = product(result, square, modulo);
    }

    square = product(square, square, modulo);
  }

  return result;
}

function primesOf(value) {
  const primes = [];
  let rest = value;

  for (let divisor = 2n; divisor * divisor <= rest; divisor++) {
    let count = 0n;

    while (rest % divisor === 0n) {
      rest /= divisor;
      count++;
    }

    if (count > 0n) {
      primes.push({ value: divisor, count });
    }
  }

  if (rest > 1n) {
    primes.push({ value: rest, count: 1n });
  }

  return primes;
}

function orderOf(value, count) {
  if (value <= 1n) {
    return 1n;
  }

  let modulo = 1n;

  for (let index = 0n; index < count; index++) {
    modulo *= value;
  }

  let order = (modulo / value) * (value - 1n);
  const candidates = primesOf(value - 1n).map((prime) => prime.value);

  if (count > 1n) {
    candidates.push(value);
  }

  for (const prime of candidates) {
    while (
      prime > 1n &&
      order % prime === 0n &&
      raised(factor, order / prime, modulo) === 1n % modulo
    ) {
      order /= prime;
    }
  }

  return order;
}

function common(a, b) {
  return b === 0n ? a : common(b, a % b);
}

const primes = primesOf(rooms);
const orders = primes.map((prime) => {
  const own = [1n];

  for (let count = 1n; count <= prime.count; count++) {
    own.push(orderOf(prime.value, count));
  }

  return own;
});

function traps(place, size, order) {
  const prime = primes[place];

  if (prime === undefined) {
    return order > 0n ? size / order : 0n;
  }

  let total = traps(place + 1n, size, order);
  let own = size * (prime.value - 1n);

  for (let count = 1n; count <= prime.count; count++) {
    const step = maxBig(1n, orders[place]?.[count] ?? 1n);
    const shared = maxBig(1n, common(order, step));

    total += traps(place + 1n, own, (order / shared) * step);
    own *= prime.value;
  }

  return total;
}

console.log(String(traps(0n, 1n, 1n)));
