import { readBigPair } from "../../../shared/shared.js";

const [rows, columns] = readBigPair();

console.log(String(columns === 1n ? rows - 1n : rows * (columns - 1n)));
