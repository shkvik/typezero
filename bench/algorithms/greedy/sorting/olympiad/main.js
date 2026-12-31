import { readInt, readInts } from "../../../shared/shared.js";

readInt();
console.log(new Set(readInts().filter((score) => score > 0)).size);
