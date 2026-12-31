import { readText } from "../../shared/shared.js";

const length = readText().length;

console.log(26 * (length + 1) - length);
