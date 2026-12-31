import { readText } from "../../../shared/shared.js";

const kDigits = "0123456789";
const kMirrored = "8..3694705";
const digits = [...readText()];
const isSame = digits.every((digit, index) => {
  const other = digits[digits.length - 1 - index] ?? "";

  return kMirrored.at(kDigits.indexOf(digit)) === other;
});

console.log(isSame ? "Yes" : "No");
