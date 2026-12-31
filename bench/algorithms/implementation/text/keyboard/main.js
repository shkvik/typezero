import { readText } from "../../../shared/shared.js";

const kKeys = "qwertyuiopasdfghjkl;zxcvbnm,./";
const step = readText() === "R" ? -1 : 1;
const typed = [...readText()];

console.log(typed.map((key) => kKeys.at(kKeys.indexOf(key) + step)).join(""));
