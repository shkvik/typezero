import { readText } from "../../shared/shared.js";

const flipped = [...readText()].filter((side) => "aeiou13579".includes(side));

console.log(flipped.length);
