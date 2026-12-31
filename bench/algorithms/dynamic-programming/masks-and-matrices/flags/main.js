import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const kSize = 9;
const kPairs = ["WB", "BW", "WR", "RW", "YB", "BY", "YR", "RY"];

function product(one, other) {
  const result = new Array(kSize * kSize).fill(0);

  for (let row = 0; row < kSize; row++) {
    for (let column = 0; column < kSize; column++) {
      let sum = 0;

      for (let middle = 0; middle < kSize; middle++) {
        const first = one[row * kSize + middle];

        sum =
          (sum +
            multiply(
              first,
              other[multiply(middle, kSize, kModulo) + column],
              kModulo,
            )) %
          kModulo;
      }

      result[row * kSize + column] = sum;
    }
  }

  return result;
}

const step = new Array(kSize * kSize).fill(0);

for (const [from, pair] of kPairs.entries()) {
  step[from * kSize + 8] = 1;

  for (const [to, next] of kPairs.entries()) {
    const line = `${pair}${next.slice(1)}`;
    const isJoined = pair.slice(1) === next.slice(0, 1);

    if (isJoined && line !== "BWR" && line !== "RWB") {
      step[from * kSize + to] = 1;
    }
  }
}

step[kSize * kSize - 1] = 1;

function flags(most) {
  if (most <= 1) {
    return most <= 0 ? 0 : 4;
  }

  let square = step.slice();
  let result = new Array(kSize * kSize).fill(0);

  for (let index = 0; index < kSize; index++) {
    result[index * kSize + index] = 1;
  }

  for (let left = most - 1; left > 0; left = Math.trunc(left / 2)) {
    if (left % 2 === 1) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  let total = 4;

  for (let from = 0; from < 8; from++) {
    total += result[multiply(from, kSize, kModulo) + 8];
  }

  return total % kModulo;
}

function different(most) {
  const both = flags(most) + flags(Math.trunc((most + 1) / 2));

  return multiply(both % kModulo, Math.trunc((kModulo + 1) / 2), kModulo);
}

const [from, to] = readPair();

console.log((different(to) - different(from - 1) + kModulo) % kModulo);
