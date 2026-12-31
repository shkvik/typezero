import { readText } from "../../../shared/shared.js";

const stones = readText();
const place = [...readText()].reduce(
  (at, color) => (stones[at] === color ? at + 1 : at),
  0,
);

console.log(place + 1);
