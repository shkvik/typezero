import { readInt, readInts } from "../../../shared/shared.js";

readInt();
console.log(Math.max(0, Math.max(0, ...readInts()) - 25));
