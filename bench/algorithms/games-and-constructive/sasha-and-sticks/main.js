import { readBigPair } from "../../shared/shared.js";

const [sticks, taken] = readBigPair();
const turns = taken === 0n ? 0n : sticks / taken;

console.log(turns % 2n === 1n ? "YES" : "NO");
