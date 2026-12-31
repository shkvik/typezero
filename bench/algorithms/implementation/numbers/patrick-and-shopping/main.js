import { readTriple } from "../../../shared/shared.js";

const [first, second, between] = readTriple();
const ways = [
  first + second + between,
  2 * (first + second),
  2 * (first + between),
  2 * (second + between),
];

console.log(Math.min(...ways));
