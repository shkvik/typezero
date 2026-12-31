import { readInt, readText } from "../../shared/shared.js";

const cards = readInt();
const eights = [...readText()].filter((digit) => digit === "8").length;

console.log(Math.min(Math.trunc(cards / 11), eights));
