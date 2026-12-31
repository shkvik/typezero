import { readPair } from "../../shared/shared.js";

const [even, odd] = readPair();
const isPossible = Math.abs(even - odd) <= 1 && even + odd > 0;

console.log(isPossible ? "YES" : "NO");
