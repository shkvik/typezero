import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts().filter((number) => number !== 0);
const size = numbers.length;
const half = Math.trunc(size / 2);
const low = numbers.slice(0, half);
const high = numbers.slice(half);

function sumsOf(list) {
  const all = [[0]];

  for (let mask = 1; mask < 1 << list.length; mask++) {
    let last = 0;

    while (((mask >> last) & 1) === 0) {
      last++;
    }

    const own = list[last] ?? 0;
    const before = all[mask & (mask - 1)] ?? [];
    const merged = [];
    let first = 0;
    let second = 0;

    while (first < before.length || second < before.length) {
      const one = before[first] ?? 0;
      const other = (before[second] ?? 0) + own;
      const isFirst =
        second >= before.length || (first < before.length && one <= other);

      if (isFirst) {
        merged.push(one);
        first++;
      } else {
        merged.push(other);
        second++;
      }
    }

    all.push(merged);
  }

  return all;
}

const lowSums = sumsOf(low);
const highSums = sumsOf(high);

function isGood(mask) {
  const first = lowSums[mask & ((1 << half) - 1)] ?? [];
  const second = highSums[mask >> half] ?? [];
  let sum = 0;
  let count = 0;

  for (const [index, number] of numbers.entries()) {
    if (((mask >> index) & 1) === 1) {
      sum += number;
      count++;
    }
  }

  if ((Math.abs(sum) + count) % 2 === 0) {
    return false;
  }

  const needed = Math.abs(sum) < count ? 3 : 1;
  let above = second.length;
  let below = second.length;
  let found = 0;

  for (const one of first) {
    while (above > 0 && 2 * (one + (second[above - 1] ?? 0)) >= sum + count) {
      above--;
    }

    while (below > 0 && 2 * (one + (second[below - 1] ?? 0)) > sum - count) {
      below--;
    }

    found += above - below;

    if (found >= needed) {
      return true;
    }
  }

  return false;
}

const groups = new Array(1 << size).fill(0);
const all = (1 << size) - 1;

for (let mask = 1; mask <= all; mask++) {
  if ((groups[mask] ?? 0) > 0 || !isGood(mask)) {
    continue;
  }

  const rest = all ^ mask;

  for (let part = rest; ; part = (part - 1) & rest) {
    const count = (groups[part] ?? 0) + 1;

    if (count > (groups[part | mask] ?? 0)) {
      if (part | (mask >= 0) && part | (mask < groups.length)) {
        groups[part | mask] = count;
      }
    }

    if (part === 0) {
      break;
    }
  }
}

console.log(size - (groups[all] ?? 0));
