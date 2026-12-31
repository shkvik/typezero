import { readText } from "../../shared/shared.js";

const text = readText();
const middle = text.slice(1, -1).replaceAll("dot", ".");
const place = middle.indexOf("at");
const start = middle.slice(0, place);
const end = middle.slice(place + 2);

console.log(`${text.slice(0, 1)}${start}@${end}${text.slice(-1)}`);
