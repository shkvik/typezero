import { readInts } from "../../shared/shared.js";

const [a = 0, b = 0, c = 0] = readInts().sort((one, other) => one - other);

console.log(Math.max(0, c - a - b + 1));
