import { readText } from "../../../shared/shared.js";

const digits = readText();
const first = digits.indexOf("1");
const zeroes = [...digits.slice(Math.max(0, first))].filter(
  (digit) => digit === "0",
);

console.log(first >= 0 && zeroes.length >= 6 ? "yes" : "no");
