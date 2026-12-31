import { maxBig, minBig, readBigInt } from "../../../shared/shared.js";

const kInner = 998244353n;
const kOuter = 1000000007n;
const kBlock = 1000000n;
const last = readBigInt();
const digits = BigInt(String(last).length);
const tens = [1n];

for (let index = 0n; index < 13n; index++) {
  tens.push((tens[index] ?? 0) * 10n);
}

function slope(value, length, most) {
  let sum = -value;
  let rest = value;

  for (let index = 0n; index < length && rest > 0n; index++) {
    sum += rest;
    rest /= 10n;
  }

  for (let other = length + 1n; other <= most; other++) {
    sum += value * (tens[other - length] ?? 0);
  }

  return sum;
}

function near(value) {
  return ((value % kInner) + kInner) % kInner;
}

function lowerBound(list, wanted) {
  let low = 0n;
  let high = BigInt(list.length);

  while (low < high) {
    const middle = (low + high) / 2n;

    if ((list[middle] ?? 0) < wanted) {
      low = middle + 1n;
    } else {
      high = middle;
    }
  }

  return low;
}

function rangeSum(from, to, length, most, base) {
  if (from > to) {
    return 0n;
  }

  const direct = (low, high) => {
    let sum = 0n;

    for (let value = low; value <= high; value++) {
      sum += near(slope(value, length, most) + base);
    }

    return sum % kOuter;
  };
  const first = (from + kBlock - 1n) / kBlock;
  const end = (to + 1n) / kBlock;

  if (first >= end) {
    return direct(from, to);
  }

  const inner = [];

  for (let value = 0n; value < kBlock; value++) {
    inner.push(near(slope(value, length, most)));
  }

  inner.sort((a, b) => Number(a - b));

  const all = inner.reduce((sum, value) => sum + value, 0n) % kOuter;
  let total = direct(from, first * kBlock - 1n) + direct(end * kBlock, to);

  for (let block = first; block < end; block++) {
    const own = near(slope(block * kBlock, length, most) + base);
    const over = kBlock - lowerBound(inner, kInner - own);

    total = (total + own * kBlock + all - ((over * kInner) % kOuter)) % kOuter;
  }

  return total;
}

const ones = tens
  .slice(0, Number(digits))
  .reduce((sum, unit) => sum + unit, 0n);

function main() {
  let total = 0n;

  for (let length = 1n; length <= digits; length++) {
    const from = tens[length - 1n] ?? 0;
    const to = minBig(last, (tens[length] ?? 0) - 1n);
    const base = length - ones;

    if (length === digits) {
      total += rangeSum(from, to, length, digits, base);
    } else {
      const middle = (last + 1n) / maxBig(1n, tens[digits - length] ?? 0);

      total += rangeSum(from, minBig(to, middle), length, digits, base);
      total += rangeSum(
        maxBig(from, middle + 1n),
        to,
        length,
        digits - 1n,
        base + last + 1n,
      );
    }
  }

  console.log(String(((total % kOuter) + kOuter) % kOuter));
}

main();
