import { readInts, readPair } from "../../../shared/shared.js";

const kFar = 1000000000000;
const kLevels = 41;
const [size, repeats] = readPair();
const opened = readInts();
const closed = readInts();

function product(one, other) {
  const result = new Array(kLevels * kLevels).fill(kFar);

  for (let from = 0; from < kLevels; from++) {
    for (let middle = 0; middle < kLevels; middle++) {
      const start = one[from * kLevels + middle];

      if (start >= kFar) {
        continue;
      }

      for (let to = 0; to < kLevels; to++) {
        const cell = from * kLevels + to;
        const cost = start + other[middle * kLevels + to];

        if (cost < result[cell]) {
          result[cell] = cost;
        }
      }
    }
  }

  return result;
}

function period() {
  const result = [];

  for (let from = 0; from < kLevels; from++) {
    let costs = new Array(kLevels + size + 1).fill(kFar);

    costs[from] = 0;

    for (let place = 0; place < size; place++) {
      const next = new Array(kLevels + size + 1).fill(kFar);

      for (const [level, cost] of costs.entries()) {
        const up = cost + opened[place];
        const down = cost + closed[place];

        if (level + 1 < next.length) {
          next[level + 1] = Math.min(next[level + 1], up);
        }

        if (level > 0) {
          next[level - 1] = Math.min(next[level - 1], down);
        }
      }

      costs = next;
    }

    result.push(...costs.slice(0, kLevels));
  }

  return result;
}

function main() {
  let square = period();
  let result = new Array(kLevels * kLevels).fill(kFar);

  for (let level = 0; level < kLevels; level++) {
    result[level * kLevels + level] = 0;
  }

  for (let left = repeats; left > 0; left = Math.trunc(left / 2)) {
    if (left % 2 === 1) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  console.log(result[0]);
}

main();
