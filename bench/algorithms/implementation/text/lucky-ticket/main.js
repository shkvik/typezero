import { readInt, readText } from "../../../shared/shared.js";

const size = readInt();
const digits = [...readText()];
const fours = (part) => part.filter((digit) => digit === "4").length;
const isLucky = digits.every((digit) => digit === "4" || digit === "7");
const isEqual =
  fours(digits.slice(0, Math.trunc(size / 2))) ===
  fours(digits.slice(Math.trunc(size / 2)));

console.log(isLucky && isEqual ? "YES" : "NO");
