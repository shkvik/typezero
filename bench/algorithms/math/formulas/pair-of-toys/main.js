import { readPair } from "../../../shared/shared.js";

const [toys, sum] = readPair();
const low = Math.max(1, sum - toys);
const high = Math.trunc((sum - 1) / 2);

console.log(Math.max(0, high - low + 1));
