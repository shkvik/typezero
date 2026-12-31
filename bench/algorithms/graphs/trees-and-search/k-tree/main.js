import { readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [weight, children, needed] = readTriple();

function paths(most) {
  const ways = [1];

  for (let sum = 1; sum <= weight; sum++) {
    let count = 0;

    for (let edge = 1; edge <= Math.min(most, sum); edge++) {
      count += ways[sum - edge];
    }

    ways.push(count % kModulo);
  }

  return ways[weight];
}

console.log((paths(children) - paths(needed - 1) + kModulo) % kModulo);
