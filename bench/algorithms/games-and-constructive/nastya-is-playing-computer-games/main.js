import { readPair } from "../../shared/shared.js";

const [count, start] = readPair();

console.log(3 * count + Math.min(start - 1, count - start));
