import { Table, readInt, readInts } from "../../shared/shared.js";

const nodes = readInt();
const least = new Table(nodes, nodes, 0);
const most = new Table(nodes, nodes, 0);
const active = new Table(nodes, nodes, 0);

for (let pipe = 0; pipe < Math.trunc((nodes * (nodes - 1)) / 2); pipe++) {
  const [from = 1, to = 1, low = 0, high = 0, cost = 0] = readInts();

  least.set(from - 1, to - 1, low);
  most.set(from - 1, to - 1, high);
  active.set(from - 1, to - 1, cost);
}

function pour(from, to, left, code, paid, goals) {
  if (to === nodes) {
    if (left === 0 || from === 0) {
      goals.set(code, Math.max(goals.get(code) ?? -1, paid));
    }

    return;
  }

  for (let flow = least.get(from, to); flow <= most.get(from, to); flow++) {
    if (from > 0 && flow > left) {
      break;
    }

    const own = flow > 0 ? active.get(from, to) + flow * flow : 0;
    const moved = code + (flow << (5 * to));

    pour(from, to + 1, left - flow, moved, paid + own, goals);
  }
}

function main() {
  let states = new Map();

  pour(0, 1, 0, 0, 0, states);

  for (let node = 1; node + 1 < nodes; node++) {
    const next = new Map();

    for (const [state, paid] of states) {
      const amount = (state >> (5 * node)) & 31;

      pour(node, node + 1, amount, state - (amount << (5 * node)), paid, next);
    }

    states = next;
  }

  let fuel = -1;
  let sum = -1;

  for (const [state, paid] of states) {
    const amount = state >> (5 * (nodes - 1));

    if (fuel < 0 || amount < fuel || (amount === fuel && paid > sum)) {
      fuel = amount;
      sum = paid;
    }
  }

  console.log(`${fuel} ${sum}`);
}

main();
