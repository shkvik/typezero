import { readText } from "../../shared/shared.js";

const word = readText();
const upper = [...word].filter((letter) => letter !== letter.toLowerCase());
const isUpper = 2 * upper.length > word.length;

console.log(isUpper ? word.toUpperCase() : word.toLowerCase());
