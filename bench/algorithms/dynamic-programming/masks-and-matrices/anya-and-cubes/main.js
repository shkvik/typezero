import { readBigInts, readBigTriple } from "../../../shared/shared.js";

const [, stickers, goal] = readBigTriple();
const cubes = readBigInts();
const half = BigInt(cubes.length) / 2n;
const kWidth = 27n;
const slots = new Map();
const counts = [];

function factorial(value) {
  if (value > 18n) {
    return goal + 1n;
  }

  let product = 1n;

  for (let factor = 2n; factor <= value; factor++) {
    product *= factor;
  }

  return product;
}

function collect(index, sum, used) {
  if (sum > goal || used > stickers) {
    return;
  }

  if (index === half) {
    const slot = slots.get(sum) ?? BigInt(slots.size);

    if (slot === BigInt(slots.size)) {
      slots.set(sum, slot);

      for (let place = 0n; place < kWidth; place++) {
        counts.push(0n);
      }
    }

    if (slot * kWidth + used >= 0 && slot * kWidth + used < counts.length) {
      counts[slot * kWidth + used] += 1n;
    }

    return;
  }

  const own = cubes[index] ?? 0;

  collect(index + 1n, sum, used);
  collect(index + 1n, sum + own, used);
  collect(index + 1n, sum + factorial(own), used + 1n);
}

function match(index, sum, used) {
  if (sum > goal || used > stickers) {
    return 0n;
  }

  if (index === BigInt(cubes.length)) {
    const slot = slots.get(goal - sum);

    return slot === undefined
      ? 0n
      : (counts[slot * kWidth + stickers - used] ?? 0);
  }

  const own = cubes[index] ?? 0;

  return (
    match(index + 1n, sum, used) +
    match(index + 1n, sum + own, used) +
    match(index + 1n, sum + factorial(own), used + 1n)
  );
}

collect(0n, 0n, 0n);

for (let place = 1n; place < BigInt(counts.length); place++) {
  if (place % kWidth !== 0n) {
    if (place >= 0 && place < counts.length) {
      counts[place] += counts[place - 1n] ?? 0;
    }
  }
}

console.log(String(match(half, 0n, 0n)));
