import { readText } from "../../shared/shared.js";

const digits = readText().replace(/0+$/, "");
const backwards = digits.split("").reverse().join("");

console.log(digits === backwards ? "YES" : "NO");
