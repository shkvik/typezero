import { readTriple } from "../../../shared/shared.js";

const [width, height, stone] = readTriple();
const stonesFor = (side) =>
  stone === 0 ? 0 : Math.trunc((side + stone - 1) / stone);

console.log(stonesFor(width) * stonesFor(height));
