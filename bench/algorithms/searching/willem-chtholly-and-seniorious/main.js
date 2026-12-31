import { powerBig, readInts } from "../../shared/shared.js";

const [size, operations, start, most] = readInts();
let state = start;

function next(limit) {
  const value = state;
  state = (value * 7 + 13) % 1000000007;
  return value % limit;
}

/** The parts of the row with equal values, each one goes up to the next; the last one is a guard. */
const parts = [];
for (let place = 1; place <= size; place++) {
  parts.push({ from: place, value: next(most) + 1 });
}
parts.push({ from: size + 1, value: 0 });

function split(place) {
  let low = 0;
  let high = parts.length;
  while (high - low > 1) {
    const middle = Math.floor((low + high) / 2);
    if (parts[middle].from <= place) {
      low = middle;
    } else {
      high = middle;
    }
  }
  if (parts[low].from === place) {
    return low;
  }
  parts.splice(low + 1, 0, { from: place, value: parts[low].value });
  return low + 1;
}

function lengthOf(index) {
  return parts[index + 1].from - parts[index].from;
}

function smallest(from, to, rank) {
  const found = [];
  for (let index = from; index < to; index++) {
    found.push({ length: lengthOf(index), value: parts[index].value });
  }
  found.sort((a, b) => a.value - b.value);
  let left = rank;
  for (const part of found) {
    left -= part.length;
    if (left <= 0) {
      return part.value;
    }
  }
}

function sum(from, to, exponent, modulo) {
  let total = 0n;
  for (let index = from; index < to; index++) {
    const own = powerBig(BigInt(parts[index].value), BigInt(exponent), BigInt(modulo));
    total += own * BigInt(lengthOf(index));
  }
  return total % BigInt(modulo);
}

for (let step = 0; step < operations; step++) {
  const kind = next(4) + 1;
  const one = next(size) + 1;
  const other = next(size) + 1;
  const left = Math.min(one, other);
  const right = Math.max(one, other);
  const x = next(kind === 3 ? right - left + 1 : most) + 1;
  const y = kind === 4 ? next(most) + 1 : 1;
  const from = split(left);
  const to = split(right + 1);
  if (kind === 1) {
    for (let index = from; index < to; index++) {
      parts[index].value += x;
    }
  } else if (kind === 2) {
    parts.splice(from, to - from, { from: left, value: x });
  } else if (kind === 3) {
    console.log(smallest(from, to, x));
  } else {
    console.log(String(sum(from, to, x, y)));
  }
}
