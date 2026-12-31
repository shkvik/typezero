import { readInts, readPair } from "../../../shared/shared.js";

const [, place] = readPair();
const scores = readInts();
const least = Math.max(1, scores[place - 1]);

console.log(scores.filter((score) => score >= least).length);
