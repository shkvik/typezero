import { readInt, readInts } from "../../../shared/shared.js";

readInt();
console.log(readInts().reduce((sum, own) => sum + Math.abs(own), 0));
