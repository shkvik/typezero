import { readInt } from "../../../shared/shared.js";

const store = {
  ties: readInt(),
  scarves: readInt(),
  vests: readInt(),
  jackets: readInt(),
};
const first = readInt();
const second = readInt();

function costWith(suits) {
  const rest = Math.min(store.scarves, store.vests, store.jackets - suits);

  return suits * first + rest * second;
}

function bestCost() {
  let best = 0;

  for (let suits = 0; suits <= Math.min(store.ties, store.jackets); suits++) {
    best = Math.max(best, costWith(suits));
  }

  return best;
}

console.log(bestCost());
