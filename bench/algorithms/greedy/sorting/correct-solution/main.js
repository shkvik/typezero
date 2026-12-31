import { readText } from "../../../shared/shared.js";

const digits = [...readText()].sort();
const answer = readText();
const place = digits.findIndex((digit) => digit !== "0");

if (place > 0) {
  const [first = ""] = digits.splice(place, 1);

  digits.unshift(first);
}

console.log(digits.join("") === answer ? "OK" : "WRONG_ANSWER");
