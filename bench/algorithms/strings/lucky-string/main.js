import { readInt } from "../../shared/shared.js";

const size = readInt();

console.log(
  "abcd".repeat(Math.max(0, Math.trunc(size / 4) + 1)).slice(0, size),
);
