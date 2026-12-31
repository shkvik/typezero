import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();

console.log(Math.min(rows, columns) % 2 === 1 ? "Akshat" : "Malvika");
