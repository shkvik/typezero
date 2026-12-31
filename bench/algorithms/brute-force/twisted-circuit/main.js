import { readInt } from "../../shared/shared.js";

const a = readInt();
const b = readInt();
const c = readInt();
const d = readInt();

console.log(((a ^ b) & (c | d)) ^ ((b & c) | (a ^ d)));
