import { readInt } from "../../../shared/shared.js";

const kRecipe = [1, 2, 4];
const portions = kRecipe.map((share) =>
  share === 0 ? 0 : Math.trunc(readInt() / share),
);
const [lemons = 0, apples = 0, pears = 0] = portions;

console.log(7 * Math.min(lemons, apples, pears));
