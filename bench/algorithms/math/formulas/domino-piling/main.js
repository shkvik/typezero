import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();

console.log(Math.trunc((rows * columns) / 2));
