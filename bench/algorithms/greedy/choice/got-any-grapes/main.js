import { readTriple } from "../../../shared/shared.js";

const [x, y, z] = readTriple();
const [green, purple, black] = readTriple();
const isEnough =
  green >= x && green - x + purple >= y && green + purple + black >= x + y + z;

console.log(isEnough ? "YES" : "NO");
