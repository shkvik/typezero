import { readText } from "../../../shared/shared.js";

const digits = [...readText().slice(1)];

console.log(
  digits.reduce(
    (sum, digit) => sum + (digit === "0" ? 9 : "0123456789".indexOf(digit)),
    1,
  ),
);
