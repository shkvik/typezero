import { multiply, readTriple } from "../../../shared/shared.js";

const [length, depth, modulo] = readTriple();

function times(one, other) {
  return multiply(one % modulo, other % modulo, modulo);
}

function pairsOf(count) {
  return (count * (count - 1)) / 2;
}

function pieces() {
  let sizes = new Map([[length, 1]]);

  for (let level = 1; level < depth; level++) {
    const next = new Map();
    const put = (size, count) => next.set(size, (next.get(size) ?? 0) + count);

    for (const [size, count] of sizes) {
      if (size <= 1) {
        put(size, count);
      } else {
        put(Math.floor(size / 2), count);
        put(Math.ceil(size / 2), count);
      }
    }

    sizes = next;

    if (sizes.size === 1 && sizes.has(1)) {
      break;
    }
  }

  return [...sizes];
}

const inverses = [0, 1];
const harmonic = [0, 1];

for (let index = 2; index <= 2 * length + 2; index++) {
  inverses.push(times(modulo - Math.floor(modulo / index), inverses[modulo % index]));
  harmonic.push((harmonic[index - 1] + inverses[index]) % modulo);
}

function between(first, second) {
  let sum = times(first * second, inverses[2]);

  for (let place = 1; place <= first; place++) {
    sum += harmonic[place] - harmonic[place + second];
  }

  return ((sum % modulo) + modulo) % modulo;
}

const sizes = pieces();
let total = 0;

for (const [index, [size, count]] of sizes.entries()) {
  total += times(times(pairsOf(size), inverses[2]), count);
  total += times(pairsOf(count), between(size, size));

  for (const [other, amount] of sizes.slice(index + 1)) {
    total += times(count * amount, between(size, other));
  }
}

console.log(total % modulo);
