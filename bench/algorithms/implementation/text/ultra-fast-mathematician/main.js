import { readText } from "../../../shared/shared.js";

const first = [...readText()];
const second = [...readText()];

console.log(
  first.map((digit, index) => (digit === second[index] ? "0" : "1")).join(""),
);
