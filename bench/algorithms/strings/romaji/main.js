import { readText } from "../../shared/shared.js";

const letters = [...readText()];
const isVowel = (letter) => "aouie".includes(letter);
const isFine = letters.every((letter, index) => {
  const next = letters[index + 1];

  return (
    isVowel(letter) || letter === "n" || (next !== undefined && isVowel(next))
  );
});

console.log(isFine ? "YES" : "NO");
