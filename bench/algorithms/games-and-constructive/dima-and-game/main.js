import { maxBig, minBig, readBigPair } from "../../shared/shared.js";

const kModulo = 1000000007n;
const [count, limit] = readBigPair();

const ranges = [{ from: 1n, to: 2n, nimber: 0n }];
const totals = [0n, 0n, 0n];

function nimberAt(gap, hint) {
  let index = hint;

  while ((ranges[index]?.to ?? gap) < gap) {
    index++;
  }

  return index;
}

function main() {
  let first = 0n;
  let second = 0n;
  let gap = 3n;

  while (gap < limit) {
    const third = gap / 3n;

    first = nimberAt(third, first);
    second = nimberAt(gap - third, second);

    const one = ranges[first];
    const other = ranges[second];

    if (one === undefined || other === undefined) {
      break;
    }

    const last = minBig(3n * one.to + 2n, (3n * other.to) / 2n);
    const nimber = [0n, 1n, 2n].find(
      (value) => value !== one.nimber && value !== other.nimber,
    );
    const end = maxBig(gap, last);
    const own = ranges.at(-1);

    if (own !== undefined && own.nimber === nimber) {
      own.to = end;
    } else {
      ranges.push({ from: gap, to: end, nimber: nimber ?? 0n });
    }

    gap = end + 1n;
  }

  for (const range of ranges) {
    const low = limit - minBig(range.to, limit - 1n);
    const high = limit - range.from;

    if (low <= high) {
      const pairs = ((low + high) * (high - low + 1n)) / 2n;

      if (range.nimber >= 0 && range.nimber < totals.length) {
        totals[range.nimber] += pairs % kModulo;
      }
    }
  }

  let ways = [1n, 0n, 0n, 0n];

  for (let index = 0n; index < count; index++) {
    const next = [0n, 0n, 0n, 0n];

    for (const [state, own] of ways.entries()) {
      for (const [nimber, total] of totals.entries()) {
        const goal = state ^ nimber;

        if (goal >= 0 && goal < next.length) {
          next[goal] = ((next[goal] ?? 0) + own * (total % kModulo)) % kModulo;
        }
      }
    }

    ways = next;
  }

  console.log(
    String(((ways[1n] ?? 0) + (ways[2n] ?? 0) + (ways[3n] ?? 0)) % kModulo),
  );
}

main();
