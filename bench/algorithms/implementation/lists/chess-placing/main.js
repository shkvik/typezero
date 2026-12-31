import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const pieces = readInts().sort((first, second) => first - second);
const movesTo = (first) =>
  pieces.reduce(
    (moves, place, index) => moves + Math.abs(place - first - 2 * index),
    0,
  );

console.log(Math.min(movesTo(1), movesTo(2)));
