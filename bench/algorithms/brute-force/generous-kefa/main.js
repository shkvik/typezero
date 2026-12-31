import { readPair, readText } from "../../shared/shared.js";

const [, friends] = readPair();
const counts = new Map();

for (const color of readText()) {
  counts.set(color, (counts.get(color) ?? 0) + 1);
}

const fits = [...counts.values()].every((count) => count <= friends);

console.log(fits ? "YES" : "NO");
