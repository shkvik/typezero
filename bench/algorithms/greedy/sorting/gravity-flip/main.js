import { readInt, readInts } from "../../../shared/shared.js";

readInt();
console.log(
  readInts()
    .sort((a, b) => a - b)
    .join(" "),
);
