import { readTriple } from "../../../shared/shared.js";

const [spots, height, limits] = readTriple();
const heights = new Array(spots).fill(height);

for (let limit = 0; limit < limits; limit++) {
  const [from, to, most] = readTriple();

  for (let spot = from - 1; spot < to; spot++) {
    heights[spot] = Math.min(heights[spot], most);
  }
}

console.log(heights.reduce((sum, value) => sum + value * value, 0));
