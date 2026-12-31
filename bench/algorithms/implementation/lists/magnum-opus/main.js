import { readInts } from "../../../shared/shared.js";

const have = readInts();
const recipe = [1, 1, 2, 7, 4];
const counts = recipe.map((part, index) =>
  part > 0 ? Math.trunc(have[index] / part) : 0,
);

console.log(Math.min(100, ...counts));
