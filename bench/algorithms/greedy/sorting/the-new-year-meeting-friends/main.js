import { readInts } from "../../../shared/shared.js";

const houses = readInts();

console.log(Math.max(0, ...houses) - Math.min(100, ...houses));
