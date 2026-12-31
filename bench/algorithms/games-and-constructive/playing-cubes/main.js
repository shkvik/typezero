import { readPair } from "../../shared/shared.js";

const [red, blue] = readPair();

console.log(Math.max(red, blue) - 1, Math.min(red, blue));
