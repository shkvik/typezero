import { readText } from "../../../shared/shared.js";

const letters = [...readText().toUpperCase()].filter(
  (letter) => letter !== " " && letter !== "?",
);
const last = letters.at(-1) ?? "";

console.log("AEIOUY".includes(last) ? "YES" : "NO");
