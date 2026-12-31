import { readInt } from "../../shared/shared.js";

const health = readInt();
const kAnswers = ["1 A", "0 A", "1 B", "2 A"];

console.log(kAnswers[health % 4] ?? "");
