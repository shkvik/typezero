import { readInts, readPair } from "../../../shared/shared.js";

const [, speed] = readPair();
const scores = readInts();
const times = readInts();

function pointsFor(order) {
  let passed = 0;

  return order.reduce((points, problem) => {
    passed += times[problem] ?? 0;

    return points + Math.max(0, (scores[problem] ?? 0) - speed * passed);
  }, 0);
}

const order = scores.map((_, index) => index);
const limak = pointsFor(order);
const radewoosh = pointsFor(order.toReversed());

console.log(
  limak === radewoosh ? "Tie" : limak > radewoosh ? "Limak" : "Radewoosh",
);
