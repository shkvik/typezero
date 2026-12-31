import { readInt, readText } from "../../../shared/shared.js";

const size = readInt();
const digits = [...readText()];
const first = digits.slice(0, size).sort((first, second) => first - second);
const second = digits.slice(size).sort((first, second) => first - second);
const isLess = first.every((digit, index) => digit < (second[index] ?? ""));
const isMore = first.every((digit, index) => digit > (second[index] ?? ""));

console.log(isLess || isMore ? "YES" : "NO");
