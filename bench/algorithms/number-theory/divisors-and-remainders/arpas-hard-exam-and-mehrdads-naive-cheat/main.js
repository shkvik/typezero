import { readInt } from "../../../shared/shared.js";

const exponent = readInt();

console.log(exponent === 0 ? 1 : [6, 8, 4, 2][exponent % 4]);
