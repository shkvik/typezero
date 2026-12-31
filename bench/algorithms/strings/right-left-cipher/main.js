import { readText } from "../../shared/shared.js";

function decrypted(text) {
  const letters = [...text];
  let result = "";

  while (letters.length > 0) {
    const letter = letters.length % 2 === 0 ? letters.pop() : letters.shift();

    result = (letter ?? "") + result;
  }

  return result;
}

console.log(decrypted(readText()));
