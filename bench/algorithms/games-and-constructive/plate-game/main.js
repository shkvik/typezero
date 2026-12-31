import { readTriple } from "../../shared/shared.js";

const [length, width, radius] = readTriple();

console.log(Math.min(length, width) >= 2 * radius ? "First" : "Second");
