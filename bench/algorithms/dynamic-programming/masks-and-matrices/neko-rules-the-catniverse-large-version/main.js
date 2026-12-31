import { multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [planets, visits, reach] = readTriple();
const masks = 1 << reach;
const block = masks * masks;
const depth = visits + 1;

function ones(mask) {
  let count = 0;

  for (let rest = mask; rest > 0; rest = Math.trunc(rest / 2)) {
    count += rest % 2;
  }

  return count;
}

function product(one, other) {
  const result = new Array(depth * block).fill(0);

  for (let first = 0; first < depth; first++) {
    for (let row = 0; row < masks; row++) {
      for (let middle = 0; middle < masks; middle++) {
        const value = one[first * block + row * masks + middle];

        if (value === 0) {
          continue;
        }

        for (let second = 0; first + second < depth; second++) {
          const goal = (first + second) * block + row * masks;
          const from = second * block + middle * masks;

          for (let column = 0; column < masks; column++) {
            const sum =
              result[goal + column] +
              multiply(value, other[from + column], kModulo);

            result[goal + column] = sum % kModulo;
          }
        }
      }
    }
  }

  return result;
}

function main() {
  let square = new Array(depth * block).fill(0);
  let result = new Array(depth * block).fill(0);

  for (let mask = 0; mask < masks; mask++) {
    const moved = (mask << 1) & (masks - 1);

    result[mask * masks + mask] = 1;
    square[mask * masks + moved] += 1;
    square[block + mask * masks + (moved | 1)] += ones(mask) + 1;
  }

  for (let left = planets; left > 0; left = Math.trunc(left / 2)) {
    if (left % 2 === 1) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  let total = 0;

  for (let mask = 0; mask < masks; mask++) {
    total += result[multiply(visits, block, kModulo) + mask];
  }

  console.log(total % kModulo);
}

main();
