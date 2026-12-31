import { readText } from "../../../shared/shared.js";

const place = readText();
const row = BigInt(place.slice(0, Number(-1n))) - 1n;
const seat = BigInt("fedabc".indexOf(place.slice(Number(-1n)))) + 1n;

console.log(String((row / 4n) * 16n + (row % 2n) * 7n + seat));
