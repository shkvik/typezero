import { readBigInt, readBigInts } from "../../../shared/shared.js";

const kModulo = 998244353n;

function countBelow(bounds, xor) {
  let total = 0n;

  for (let bit = 60n; bit >= 0n; bit--) {
    const above = bounds.reduce(
      (sum, bound) => sum ^ (bound >> (bit + 1n)),
      0n,
    );
    if (above !== xor >> (bit + 1n)) {
      break;
    }

    const whole = 1n << bit;
    let tightEven = 1n;
    let tightOdd = 0n;
    let freeEven = 0n;
    let freeOdd = 0n;

    for (const bound of bounds) {
      const rest = (bound & (whole - 1n)) % kModulo;

      if (((bound >> bit) & 1n) === 1n) {
        const loose = whole % kModulo;
        const nextEven = freeOdd * rest + freeEven * loose + tightEven;
        const nextOdd = freeEven * rest + freeOdd * loose + tightOdd;

        [tightEven, tightOdd] = [
          (tightOdd * rest) % kModulo,
          (tightEven * rest) % kModulo,
        ];
        freeEven = nextEven % kModulo;
        freeOdd = nextOdd % kModulo;
      } else {
        tightEven = (tightEven * rest) % kModulo;
        tightOdd = (tightOdd * rest) % kModulo;
        freeEven = (freeEven * rest) % kModulo;
        freeOdd = (freeOdd * rest) % kModulo;
      }
    }

    total += ((xor >> bit) & 1n) === 1n ? freeOdd : freeEven;
  }

  return total % kModulo;
}

function solve(values) {
  const xor = values.reduce((sum, value) => sum ^ value, 0n);
  const gaps = BigInt(values.length) - 1n;
  let total = 0n;

  for (let mask = 0n; mask < 1n << gaps; mask++) {
    const bounds = [];
    let isAdded = true;

    for (let gap = 0n; gap < gaps; gap++) {
      if (((mask >> gap) & 1n) === 1n) {
        bounds.push(values[gap] ?? 0n);
        isAdded = !isAdded;
      } else {
        bounds.push((values[gap + 1n] ?? 0n) + 1n);
      }
    }

    const count = countBelow(bounds, xor);

    total += isAdded ? count : kModulo - count;
  }

  return total % kModulo;
}

readBigInt();
console.log(String(solve(readBigInts())));
