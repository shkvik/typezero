import { readPair } from "../../shared/shared.js";

const board = readPair();
const first = readPair();
const second = readPair();
const turns = (sides) => [
  [sides[0], sides[1]],
  [sides[1], sides[0]],
];
const fits = turns(first).some((one) =>
  turns(second).some((other) =>
    turns(board).some(
      ([width, height]) =>
        one[0] + other[0] <= width && Math.max(one[1], other[1]) <= height,
    ),
  ),
);

console.log(fits ? "YES" : "NO");
