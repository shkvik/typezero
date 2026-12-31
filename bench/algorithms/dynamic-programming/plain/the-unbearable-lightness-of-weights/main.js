import { Table, readInt, readInts } from "../../../shared/shared.js";

const count = readInt();
const amounts = new Map();

for (const mass of readInts()) {
  amounts.set(mass, (amounts.get(mass) ?? 0) + 1);
}

function revealed() {
  if (amounts.size <= 2) {
    return count;
  }

  const most = 100 * count;
  const ways = new Table(count + 1, most + 1, 0);

  ways.set(0, 0, 1);

  for (const [mass, amount] of amounts) {
    for (let taken = count; taken >= 1; taken--) {
      for (let sum = most; sum >= mass; sum--) {
        let total = ways.get(taken, sum);

        for (let same = 1; same <= Math.min(amount, taken); same++) {
          if (sum - same * mass < 0 || total >= 2) {
            break;
          }

          total += ways.get(taken - same, sum - same * mass);
        }

        ways.set(taken, sum, Math.min(2, total));
      }
    }
  }

  let best = 0;

  for (const [mass, amount] of amounts) {
    for (let taken = 1; taken <= amount; taken++) {
      if (ways.get(taken, taken * mass) === 1) {
        best = Math.max(best, taken);
      }
    }
  }

  return best;
}

console.log(revealed());
