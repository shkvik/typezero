import { readText } from "../../shared/shared.js";

const word = readText();

console.log([...readText()].reverse().join("") === word ? "YES" : "NO");
