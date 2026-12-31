import { readTriple } from "../../../shared/shared.js";

const [yellow, blue, red] = readTriple();

console.log(3 * Math.min(yellow + 1, blue, red - 1));
