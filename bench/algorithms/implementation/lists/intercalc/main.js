import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts();

console.log(Math.max(0, ...numbers) ^ numbers[numbers.length - 1]);
