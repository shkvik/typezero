import { readText } from "../../../shared/shared.js";

const letters = [...readText()];
const large = letters.some((letter) => letter >= "A" && letter <= "Z");
const small = letters.some((letter) => letter >= "a" && letter <= "z");
const digit = letters.some((letter) => letter >= "0" && letter <= "9");

console.log(
  letters.length >= 5 && large && small && digit ? "Correct" : "Too weak",
);
