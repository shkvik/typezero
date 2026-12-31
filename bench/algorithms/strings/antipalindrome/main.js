import { readText } from "../../shared/shared.js";

const letters = [...readText()];
const isPalindrome = letters.every(
  (letter, index) => letter === letters[letters.length - 1 - index],
);
const isSame = letters.every((letter) => letter === letters[0]);

if (isSame) {
  console.log(0);
} else {
  console.log(isPalindrome ? letters.length - 1 : letters.length);
}
