import { Table, readInt, readInts } from "../../../shared/shared.js";

const kNever = 1000000;

function smallestComplexity(bulbs) {
  const size = bulbs.length;
  const evens = Math.trunc(size / 2);
  let best = [new Table(1, evens + 2, 0), new Table(1, evens + 2, kNever)];

  best = [0, 1].map((_) => {
    const row = new Table(1, evens + 2, kNever);

    row.set(0, 0, 0);

    return row;
  });

  for (const bulb of bulbs) {
    const next = [0, 1].map((parity) => {
      const row = new Table(1, evens + 2, kNever);

      if (bulb !== 0 && bulb % 2 !== parity) {
        return row;
      }

      for (let used = 0; used <= evens; used++) {
        const before = parity === 0 ? used - 1 : used;
        if (before < 0) {
          continue;
        }

        const same = best[parity]?.get(0, before) ?? kNever;
        const other = best[1 - parity]?.get(0, before) ?? kNever;

        row.set(0, used, Math.min(same, other + 1));
      }

      return row;
    });

    best = next;
  }

  const ends = best.map((row) => row.get(0, evens));

  return Math.min(kNever, ...ends);
}

readInt();
console.log(smallestComplexity(readInts()));
