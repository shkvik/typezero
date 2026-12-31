import { readPair } from "../../../shared/shared.js";

const kDays = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
const [month, weekday] = readPair();

console.log(Math.trunc((kDays[month - 1] + weekday - 1 + 6) / 7));
