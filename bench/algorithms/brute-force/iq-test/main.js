import { readInt, readInts } from "../../shared/shared.js";

readInt();

const numbers = readInts();
const odd = numbers.filter((number) => number % 2 === 1).length;
const wanted = odd === 1 ? 1 : 0;

console.log(numbers.findIndex((number) => number % 2 === wanted) + 1);
