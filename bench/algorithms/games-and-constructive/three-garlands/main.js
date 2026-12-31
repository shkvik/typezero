import { readInts } from "../../shared/shared.js";

const intervals = readInts().sort((a, b) => a - b);
const key = intervals.join(" ");
const small = intervals[0] === 1 || key.startsWith("2 2 ");

console.log(small || key === "3 3 3" || key === "2 4 4" ? "YES" : "NO");
