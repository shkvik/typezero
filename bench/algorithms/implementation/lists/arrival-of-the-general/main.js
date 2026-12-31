import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const heights = readInts();
const highest = heights.reduce((most, height) => Math.max(most, height), 0);
const lowest = heights.reduce((least, height) => Math.min(least, height), 100);
const first = heights.indexOf(highest);
const last = heights.lastIndexOf(lowest);
const crossed = first > last ? 1 : 0;

console.log(first + (heights.length - 1 - last) - crossed);
