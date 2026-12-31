import { readText } from "../../../shared/shared.js";

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));
const inverted = digits.map((digit, index) =>
  index === 0 && digit === 9 ? 9 : Math.min(digit, 9 - digit),
);

console.log(inverted.join(""));
