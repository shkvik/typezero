import { Table, readText } from "../../../shared/shared.js";

const bits = [...readText()];
const noughts = bits.filter((bit) => bit === "0").length;
const goal = Math.trunc((noughts * (bits.length - noughts)) / 2);

function main() {
  let costs = new Table(noughts + 1, goal + 1, 1000);

  costs.set(0, 0, 0);

  for (const bit of bits) {
    const next = new Table(noughts + 1, goal + 1, 1000);
    const change = (count, pairs, cost) => {
      if (count <= noughts && pairs <= goal) {
        next.set(count, pairs, Math.min(next.get(count, pairs), cost));
      }
    };

    for (let count = 0; count <= noughts; count++) {
      for (let pairs = 0; pairs <= goal; pairs++) {
        const cost = costs.get(count, pairs);

        if (cost < 1000) {
          change(count + 1, pairs, cost + (bit === "0" ? 0 : 1));
          change(count, pairs + count, cost + (bit === "1" ? 0 : 1));
        }
      }
    }

    costs = next;
  }

  console.log(Math.trunc(costs.get(noughts, goal) / 2));
}

main();
