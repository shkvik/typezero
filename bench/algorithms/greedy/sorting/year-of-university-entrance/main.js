import { readInt, readInts } from "../../../shared/shared.js";

const count = readInt();
const years = readInts().sort((a, b) => a - b);

console.log(years[Math.trunc(count / 2)]);
