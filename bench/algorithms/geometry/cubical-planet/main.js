import { readInts } from "../../shared/shared.js";

const first = readInts();
const second = readInts();

console.log(first.some((place, axis) => place === second[axis]) ? "YES" : "NO");
