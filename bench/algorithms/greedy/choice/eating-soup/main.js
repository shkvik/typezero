import { readPair } from "../../../shared/shared.js";

const [cats, left] = readPair();

console.log(left === 0 ? 1 : Math.min(left, cats - left));
