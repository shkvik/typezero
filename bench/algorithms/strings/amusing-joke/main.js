import { readText } from "../../shared/shared.js";

const guest = readText();
const host = readText();
const pile = readText();
const sorted = (text) => [...text].sort().join("");

console.log(sorted(`${guest}${host}`) === sorted(pile) ? "YES" : "NO");
