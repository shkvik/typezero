import { readInts, readPair } from "../../shared/shared.js";

const [, skill] = readPair();
const problems = readInts();
const first = problems.findIndex((own) => own > skill);
const last = problems.findLastIndex((own) => own > skill);

console.log(first < 0 ? problems.length : problems.length - (last - first + 1));
