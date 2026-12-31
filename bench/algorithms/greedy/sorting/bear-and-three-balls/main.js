import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const sizes = new Set(readInts());
const isPossible = [...sizes].some((size) =>
  [size + 1, size + 2].every((other) => sizes.has(other)),
);

console.log(isPossible ? "YES" : "NO");
