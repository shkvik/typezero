import { Table, readPair, readTriple } from "../../../shared/shared.js";

const [junctions, roads, ends] = readTriple();
const links = new Array(junctions).fill(0);
const all = 1 << junctions;
const ways = new Table(all, all, 0);

for (let road = 0; road < roads; road++) {
  const [first, second] = readPair();
  const pair = (1 << (first - 1)) | (1 << (second - 1));

  links[first - 1] += 1 << (second - 1);
  links[second - 1] += 1 << (first - 1);
  ways.set(pair, pair, 1);
}

function main() {
  let total = 0;

  for (let mask = 0; mask < all; mask++) {
    for (let leaves = mask; leaves > 0; leaves = (leaves - 1) & mask) {
      const count = ways.get(mask, leaves);

      if (count === 0) {
        continue;
      }

      if (mask === all - 1) {
        let size = 0;

        for (let rest = leaves; rest > 0; rest &= rest - 1) {
          size++;
        }

        total += size === ends ? count : 0;
        continue;
      }

      for (let from = 0; from < junctions; from++) {
        if (((mask >> from) & 1) === 0) {
          continue;
        }

        for (let to = 0; to < junctions; to++) {
          const isNew = ((mask >> to) & 1) === 0;
          const next = (leaves & ~(1 << from)) | (1 << to);

          if (isNew && ((links[from] >> to) & 1) === 1 && next >> to === 1) {
            ways.add(mask | (1 << to), next, count);
          }
        }
      }
    }
  }

  console.log(total);
}

main();
