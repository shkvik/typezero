import { readTriple } from "../../../shared/shared.js";

const [x, y, steps] = readTriple();
const spare = steps - Math.abs(x) - Math.abs(y);

console.log(spare >= 0 && spare % 2 === 0 ? "Yes" : "No");
