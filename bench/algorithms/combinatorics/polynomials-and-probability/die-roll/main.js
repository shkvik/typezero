import { readPair } from "../../../shared/shared.js";

const kAnswers = ["0/1", "1/6", "1/3", "1/2", "2/3", "5/6", "1/1"];
const [first, second] = readPair();

console.log(kAnswers[7 - Math.max(first, second)] ?? "");
