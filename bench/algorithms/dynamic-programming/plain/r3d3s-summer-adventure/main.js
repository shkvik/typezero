import { maxBig, minBig, readBigTriple } from "../../../shared/shared.js";

const kMost = 2000000000n;
const [letters, zero, one] = readBigTriple();
const small = minBig(zero, one);
const large = maxBig(zero, one);
const inner = letters - 1n;

function choose(all, taken) {
  let result = 1n;

  for (let index = 0n; index < taken; index++) {
    result = (result * (all - index)) / (index + 1n);

    if (result > kMost) {
      return kMost;
    }
  }

  return result;
}

function reach(limit, level) {
  return small > 0n ? (limit - level * large) / small : 0n;
}

function nodes(limit) {
  let count = 0n;

  for (let level = 0n; level * large <= limit && count < kMost; level++) {
    count += choose(reach(limit, level) + level + 1n, level + 1n);
  }

  return count;
}

function cost(limit) {
  let sum = 0n;

  for (let level = 0n; level * large <= limit; level++) {
    const most = reach(limit, level);
    const count = choose(most + level + 1n, level + 1n);

    sum += ((count * most) / (level + 2n)) * (level + 1n) * small;
    sum += count * (level * large + small + large);
  }

  return sum;
}

if (small === 0n) {
  console.log(String(large * inner));
} else {
  let low = -1n;
  let high = small * inner + 1n;

  while (high - low > 1n) {
    const middle = low + (high - low) / 2n;

    if (nodes(middle) <= inner) {
      low = middle;
    } else {
      high = middle;
    }
  }

  const rest = inner - (low >= 0n ? nodes(low) : 0n);
  const whole = low >= 0n ? cost(low) : 0n;

  console.log(String(whole + rest * (low + 1n + small + large)));
}
