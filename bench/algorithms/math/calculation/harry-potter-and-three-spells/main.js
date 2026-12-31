import { readInts } from "../../../shared/shared.js";

const [a = 0, b = 0, c = 0, d = 0, e = 0, f = 0] = readInts();
const hasLead = b > 0 && (a === 0 || b * d * f > a * c * e);

console.log(d > 0 && (c === 0 || hasLead) ? "Ron" : "Hermione");
