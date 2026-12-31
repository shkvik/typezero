import { readPair } from "../../../shared/shared.js";

const [exams, sum] = readPair();

console.log(Math.max(0, 3 * exams - sum));
