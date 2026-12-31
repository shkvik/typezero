import { readInt } from "../../../shared/shared.js";

const length = readInt();

console.log(length % 2 === 0 && length <= 60 ? 1 << Math.trunc(length / 2) : 0);
