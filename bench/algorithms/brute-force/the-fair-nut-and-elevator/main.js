import { readInt, readInts } from "../../shared/shared.js";

readInt();

const people = readInts();

console.log(4 * people.reduce((sum, count, floor) => sum + count * floor, 0));
