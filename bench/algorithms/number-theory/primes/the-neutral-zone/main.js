import { readInts } from "../../../shared/shared.js";

const [size, ...factors] = readInts();
const middle = Math.floor(Math.sqrt(size));

// All the sums are taken modulo 2^32.
function times(one, other) {
  return Math.imul(one, other) >>> 0;
}

function sumOfPowers(count, degree) {
  if (degree === 0) {
    return count;
  }
  const parts = [count, count + 1, 2 * count + 1];
  parts[count % 2] /= 2;
  if (degree < 3) {
    parts[[0, 2, 1][count % 3]] /= degree === 2 ? 3 : 1;
    return times(times(parts[0], parts[1]), degree === 2 ? parts[2] : 1);
  }
  const line = times(parts[0], parts[1]);
  return times(line, line);
}

function powerOf(base, degree) {
  let result = 1;
  for (let step = 0; step < degree; step++) {
    result = times(result, base);
  }
  return result;
}

const isComposite = new Uint8Array(middle + 1);
const primes = [];
for (let number = 2; number <= middle; number++) {
  if (isComposite[number] === 1) {
    continue;
  }
  primes.push(number);
  for (let other = number * number; other <= middle; other += number) {
    isComposite[other] = 1;
  }
}

// The different values of size / k, the largest one first.
const points = [];
for (let value = size; value > 0; value = Math.floor(size / (Math.floor(size / value) + 1))) {
  points.push(value);
}

function place(value) {
  return value <= middle ? points.length - value : Math.floor(size / value) - 1;
}

// The sums of the powers of the primes up to each point.
function primeSums(degree) {
  const sums = new Uint32Array(points.map((point) => sumOfPowers(point, degree) - 1));
  for (const prime of primes) {
    const weight = powerOf(prime, degree);
    const before = prime > 2 ? sums[place(prime - 1)] : 0;
    for (let index = 0; index < points.length && points[index] >= prime * prime; index++) {
      sums[index] -= times(weight, sums[place(Math.floor(points[index] / prime))] - before);
    }
  }
  return sums;
}

function partOf(degree) {
  const sums = primeSums(degree);
  let part = 0;
  for (const prime of primes) {
    let count = 0;
    for (let left = Math.floor(size / prime); left > 0; left = Math.floor(left / prime)) {
      count += left;
    }
    part += times(powerOf(prime, degree), count);
  }
  for (let index = 0; index < points.length && points[index] > middle; index++) {
    const lower = Math.max(middle, points[index + 1] ?? 0);
    part += times(sums[index] - (lower > 1 ? sums[place(lower)] : 0), Math.floor(size / points[index]));
  }
  return part >>> 0;
}

let total = 0;
for (let degree = 0; degree < 4; degree++) {
  total += times(partOf(degree), factors[3 - degree]);
}
console.log(total >>> 0);
