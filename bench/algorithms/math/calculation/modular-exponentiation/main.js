import { readInt } from "../../../shared/shared.js";

const exponent = readInt();
const number = readInt();

console.log(exponent > 30 ? number : number & ((1 << exponent) - 1));
