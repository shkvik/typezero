import { readText } from "../../../shared/shared.js";

const program = readText();
const prints = ["H", "Q", "9"].some((letter) => program.includes(letter));

console.log(prints ? "YES" : "NO");
