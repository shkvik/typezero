import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, limit] = readPair();
const factorials = new Factorials(size + 3, kModulo);

function powers(value) {
  const near = ((value % kModulo) + kModulo) % kModulo;
  const result = [1];

  for (let index = 1; index <= size; index++) {
    result.push(multiply(result[index - 1] ?? 0, near, kModulo));
  }

  return result;
}

function shares(all, taken, left) {
  const result = [];

  for (let count = 0; count <= all; count++) {
    const ways = multiply(
      factorials.choose(all, count),
      taken[count] ?? 0,
      kModulo,
    );

    result.push(multiply(ways, left[all - count] ?? 0, kModulo));
  }

  return result;
}

function good(value) {
  const less = powers(value - 1);
  const more = powers(limit - value);
  const most = powers(value);
  const least = powers(limit - value + 1);
  let total = 0;

  for (let place = 1; place <= size; place++) {
    const lower = shares(place - 1, less, least);
    const upper = shares(size - place, more, most);
    let before = 0;

    for (const [count, ways] of upper.entries()) {
      total = (total + multiply(before, ways, kModulo)) % kModulo;
      before = (before + (lower[count] ?? 0)) % kModulo;
    }
  }

  return multiply(total, value, kModulo);
}

const sums = [0];

for (let value = 1; value <= size + 2; value++) {
  sums.push(((sums[value - 1] ?? 0) + good(value)) % kModulo);
}

function interpolated() {
  if (limit < sums.length) {
    return sums[limit] ?? 0;
  }

  let result = 0;

  for (const [index, sum] of sums.entries()) {
    let above = sum;
    let below = 1;

    for (let other = 0; other < sums.length; other++) {
      if (other !== index) {
        above = multiply(above, limit - other, kModulo);
        below = multiply(below, index - other + kModulo, kModulo);
      }
    }

    result =
      (result + multiply(above, power(below, kModulo - 2, kModulo), kModulo)) %
      kModulo;
  }

  return result;
}

console.log(interpolated());
