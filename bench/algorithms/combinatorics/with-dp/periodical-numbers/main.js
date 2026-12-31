import { readBigPair } from "../../../shared/shared.js";

const [low, high] = readBigPair();

function lengthOf(value) {
  let length = 0n;

  for (let rest = value; rest > 0n; rest /= 2n) {
    length++;
  }

  return length;
}

function ofLength(length, limit) {
  const isFull = length === lengthOf(limit);
  const exact = new Array(Number(length + 1n)).fill(0n);
  let total = 0n;

  for (let size = 1n; size < length; size++) {
    if (length % size !== 0n) {
      continue;
    }

    let count = 1n << (size - 1n);

    if (isFull) {
      const start = limit >> (length - size);
      let whole = 0n;

      for (let place = 0n; place < length; place += size) {
        whole = (whole << size) | start;
      }

      count = start - count + (whole <= limit ? 1n : 0n);
    }

    for (let part = 1n; part < size; part++) {
      if (size % part === 0n) {
        count -= exact[part] ?? 0;
      }
    }

    if (size >= 0 && size < exact.length) {
      exact[size] = count;
    }
    total += count;
  }

  return total;
}

function upTo(limit) {
  let total = 0n;

  for (let length = 1n; length <= lengthOf(limit); length++) {
    total += ofLength(length, limit);
  }

  return total;
}

console.log(String(upTo(high) - upTo(low - 1n)));
