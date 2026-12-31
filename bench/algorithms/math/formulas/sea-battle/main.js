import { readInts } from "../../../shared/shared.js";

const sides = readInts();
const width = sides[0];
const height = sides[1] + sides[3];

console.log(2 * (width + height) + 4);
