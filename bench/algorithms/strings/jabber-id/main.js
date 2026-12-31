import { readText } from "../../shared/shared.js";

const kLetters = "abcdefghijklmnopqrstuvwxyz0123456789_";
const isWord = (text) =>
  text.length >= 1 &&
  text.length <= 16 &&
  [...text.toLowerCase()].every((letter) => kLetters.includes(letter));

function isCorrect(text) {
  const [user = "", rest = "", ...others] = text.split("@");
  const [host = "", resource = "a", ...more] = rest.split("/");

  return (
    others.length === 0 &&
    more.length === 0 &&
    isWord(user) &&
    isWord(resource) &&
    host.length <= 32 &&
    host.split(".").every((word) => isWord(word))
  );
}

console.log(isCorrect(readText()) ? "YES" : "NO");
