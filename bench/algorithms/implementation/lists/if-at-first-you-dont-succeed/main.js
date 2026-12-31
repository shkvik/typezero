import { readInts } from "../../../shared/shared.js";

const [first = 0, second = 0, both = 0, group = 0] = readInts();
const passed = first + second - both;
const isFine = both <= Math.min(first, second) && passed < group;

console.log(isFine ? group - passed : -1);
