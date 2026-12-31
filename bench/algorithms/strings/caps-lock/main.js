import { readText } from "../../shared/shared.js";

const word = readText();
const rest = word.slice(1);

if (rest === rest.toUpperCase()) {
  const letters = [...word].map((letter) =>
    letter === letter.toUpperCase()
      ? letter.toLowerCase()
      : letter.toUpperCase(),
  );

  console.log(letters.join(""));
} else {
  console.log(word);
}
