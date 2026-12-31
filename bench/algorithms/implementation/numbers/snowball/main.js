import { readPair } from "../../../shared/shared.js";

function finalWeight(start, top, stones) {
  let weight = start;

  for (let height = top; height > 0; height--) {
    weight = Math.max(0, weight + height - (stones.get(height) ?? 0));
  }

  return weight;
}

const [weight, height] = readPair();
const stones = new Map();

for (let index = 0; index < 2; index++) {
  const [stone, place] = readPair();

  stones.set(place, stone);
}

console.log(finalWeight(weight, height, stones));
