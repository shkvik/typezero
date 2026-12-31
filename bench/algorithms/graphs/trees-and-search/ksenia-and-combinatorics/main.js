import {
  Factorials,
  Table,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const kHalf = 500_000_004;
const [count, wanted] = readPair();
const factorials = new Factorials(count, kModulo);
const free = new Table(count + 1, count + 1, 0);
const covered = new Table(count + 1, count + 1, 0);

free.set(0, 0, 0);
free.set(1, 0, 1);

function parts(size) {
  const result = [];

  for (let matching = 0; matching <= Math.trunc(size / 2); matching++) {
    const open = free.get(size, matching);
    const closed = covered.get(size, matching);

    if (open > 0) {
      result.push({ size, matching, covered: false, ways: open });
    }

    if (closed > 0) {
      result.push({ size, matching, covered: true, ways: closed });
    }
  }

  return result;
}

function include(size, first, second, share) {
  const matching = first.matching + second.matching;
  const ways = multiply(
    multiply(first.ways, second.ways, kModulo),
    share,
    kModulo,
  );
  const labels = factorials.choose(size - 1, first.size);
  const own = multiply(multiply(ways, labels, kModulo), size, kModulo);

  if (first.covered && second.covered) {
    free.set(size, matching, (free.get(size, matching) + own) % kModulo);
  } else {
    const next = matching + 1;

    covered.set(size, next, (covered.get(size, next) + own) % kModulo);
  }
}

for (let size = 2; size <= count; size++) {
  for (const part of parts(size - 1)) {
    include(size, part, { size: 0, matching: 0, covered: true, ways: 1 }, 1);
  }

  for (let first = 1; first < size - 1; first++) {
    const others = parts(size - 1 - first);

    for (const part of parts(first)) {
      for (const other of others) {
        include(size, part, other, kHalf);
      }
    }
  }
}

const total = free.get(count, wanted) + covered.get(count, wanted);
const share = power(count, kModulo - 2, kModulo);

console.log(wanted > count ? 0 : multiply(total % kModulo, share, kModulo));
