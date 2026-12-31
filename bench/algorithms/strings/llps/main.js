import { readText } from "../../shared/shared.js";

const letters = [...readText()].sort();
const largest = letters.at(-1) ?? "";

console.log(letters.filter((letter) => letter === largest).join(""));
