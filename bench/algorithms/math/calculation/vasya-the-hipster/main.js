import { readPair } from "../../../shared/shared.js";

const [red, blue] = readPair();
const mixed = Math.min(red, blue);

console.log(`${mixed} ${Math.trunc((Math.max(red, blue) - mixed) / 2)}`);
