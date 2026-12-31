import { readInt } from "../../../shared/shared.js";

const inches = Math.trunc((readInt() + 1) / 3);

console.log(Math.trunc(inches / 12), inches % 12);
