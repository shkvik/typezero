import { readBigPair } from "../../shared/shared.js";

const [houses, person] = readBigPair();

function settled(length, distance) {
  const known = new Map();
  const count = (size) => {
    const middle = (size + 1n) / 2n;

    if (middle < distance || size <= 0n) {
      return 0n;
    }

    const ready = known.get(size);

    if (ready !== undefined) {
      return ready;
    }

    const own = 1n + count(middle - 1n) + count(size - middle);

    known.set(size, own);

    return own;
  };

  return count(length);
}

function find() {
  if (person === 1n) {
    return 1n;
  }

  if (person === 2n) {
    return houses;
  }

  const wanted = person - 2n;
  let low = 1n;
  let high = houses;

  while (high - low > 1n) {
    const middle = low + (high - low) / 2n;

    if (settled(houses - 2n, middle) >= wanted) {
      low = middle;
    } else {
      high = middle;
    }
  }

  const exact = (length) => settled(length, low) - settled(length, low + 1n);
  let rank = wanted - settled(houses - 2n, low + 1n);
  let left = 1n;
  let length = houses - 2n;

  while (true) {
    const middle = (length + 1n) / 2n;

    if (middle <= low) {
      return low === 1n ? left + rank : left + middle;
    }

    const first = exact(middle - 1n);

    if (rank <= first) {
      length = middle - 1n;
    } else {
      rank -= first;
      left += middle;
      length -= middle;
    }
  }
}

console.log(String(find()));
