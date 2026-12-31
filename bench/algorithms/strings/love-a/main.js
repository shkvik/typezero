import { readText } from "../../shared/shared.js";

const text = readText();
const letters = text.split("a").length - 1;

console.log(Math.min(text.length, 2 * letters - 1));
