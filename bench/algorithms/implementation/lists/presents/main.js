import { readInt, readInts } from "../../../shared/shared.js";

const size = readInt();
const givers = readInts();
const friends = Array.from(
  { length: Math.max(0, size) },
  (_, index) => givers.indexOf(index + 1) + 1,
);

console.log(friends.join(" "));
