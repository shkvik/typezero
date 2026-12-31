import { Table, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [planets, visits, reach] = readTriple();
const full = (1 << reach) - 1;
function ones(mask) {
  let count = 0;

  for (let rest = mask; rest > 0; rest = Math.trunc(rest / 2)) {
    count += rest % 2;
  }

  return count;
}

function main() {
  let ways = new Table(visits + 1, full + 1, 0);

  ways.set(0, 0, 1);

  for (let planet = 0; planet < planets; planet++) {
    const next = new Table(visits + 1, full + 1, 0);

    for (let taken = 0; taken <= visits; taken++) {
      for (let mask = 0; mask <= full; mask++) {
        const count = ways.get(taken, mask) % kModulo;

        if (count === 0) {
          continue;
        }

        const moved = (mask << 1) & full;

        next.add(taken, moved, count);

        if (taken < visits) {
          next.add(taken + 1, moved | 1, count * (ones(mask) + 1));
        }
      }
    }

    ways = next;
  }

  let total = 0;

  for (let mask = 0; mask <= full; mask++) {
    total = (total + ways.get(visits, mask)) % kModulo;
  }

  console.log(total);
}

main();
