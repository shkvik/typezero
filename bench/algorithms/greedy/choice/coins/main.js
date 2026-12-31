import { readPair } from "../../../shared/shared.js";

const [largest, sum] = readPair();

console.log(largest === 0 ? 0 : Math.trunc((sum + largest - 1) / largest));
