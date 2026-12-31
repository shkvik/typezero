import { readInts, readPair } from "../../../shared/shared.js";

const kFar = 1000000000000;
const [chests, keys] = readPair();
const coins = readInts();
const prices = readInts();
const steps = [1];

for (let key = 0; key < keys; key++) {
  steps.push(steps[key] * 5);
}

const states = steps[keys];
function spread(locks, state, key, left, paid, goals) {
  if (left === 0) {
    goals[state] = Math.min(goals[state], paid);

    return;
  }

  if (key === keys) {
    return;
  }

  const step = Math.max(1, steps[key]);
  const room = prices[key] - (Math.trunc(state / step) % 5);

  for (let own = 0; own <= Math.min(room, left); own++) {
    const cost = own > 0 ? locks[key] : 0;

    spread(locks, state + own * step, key + 1, left - own, paid + cost, goals);
  }
}

function main() {
  let costs = new Array(states).fill(kFar);

  costs[0] = 0;

  for (let chest = 0; chest < chests; chest++) {
    const locks = readInts();
    const next = new Array(states).fill(kFar);

    for (const [state, paid] of costs.entries()) {
      if (paid < kFar) {
        spread(locks, state, 0, coins[chest], paid, next);
      }
    }

    costs = next;
  }

  const best = costs.reduce((least, cost) => Math.min(least, cost), kFar);

  console.log(best === kFar ? -1 : best);
}

main();
