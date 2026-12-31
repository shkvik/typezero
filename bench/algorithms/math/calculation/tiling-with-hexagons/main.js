import { readTriple } from "../../../shared/shared.js";

const [a, b, c] = readTriple();

console.log(a * b + b * c + c * a - a - b - c + 1);
