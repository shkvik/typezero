import { readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, times] = readPair();

function partitions(isTriangular) {
  const ways = new Array(size + 1).fill(0);

  if (0 >= 0 && 0 < ways.length) {
    ways[0] = 1;
  }

  for (let index = 1; index <= size; index++) {
    const part = isTriangular ? Math.trunc((index * (index + 1)) / 2) : index;

    for (let sum = part; sum <= size; sum++) {
      if (sum >= 0 && sum < ways.length) {
        ways[sum] = ((ways[sum] ?? 0) + (ways[sum - part] ?? 0)) % kModulo;
      }
    }
  }

  return ways.slice(1).reduce((sum, count) => (sum + count) % kModulo, 0);
}

function isPossible(counts) {
  let list = counts.slice();

  for (let step = 1; step < times; step++) {
    const next = [];
    let sum = 0;

    for (const [index, count] of list.entries()) {
      sum += (index + 1) * count;

      if (sum > size) {
        return false;
      }

      for (let own = 0; own < count; own++) {
        next.push(index + 1);
      }
    }

    if (next.length === 1) {
      return true;
    }

    next.reverse();
    list = next;
  }

  return list.reduce((sum, count) => sum + count, 0) <= size;
}

function search(counts) {
  const last = counts[counts.length - 1] ?? 0;
  let found = 0;

  for (let count = 1; counts.length === 0 || count <= last; count++) {
    const next = [...counts, count];

    if (!isPossible(next)) {
      break;
    }

    found += 1 + search(next);
  }

  return found;
}

if (times <= 2) {
  console.log(partitions(times === 2));
} else {
  console.log(search([]) % kModulo);
}
