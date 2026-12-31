import { readInt, readText } from "../../../shared/shared.js";

const text = readText().toLowerCase();
const count = readInt();
const kLetters = "abcdefghijklmnopqrstuvwxyz";
const letters = [...text].map((letter) =>
  kLetters.indexOf(letter) < count ? letter.toUpperCase() : letter,
);

console.log(letters.join(""));
