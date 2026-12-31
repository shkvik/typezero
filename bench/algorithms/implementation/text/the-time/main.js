import { readInt, readText } from "../../../shared/shared.js";

const [hours = 0, minutes = 0] = readText()
  .split(":")
  .map((part) => Number(part));
const later = hours * 60 + minutes + readInt();
const two = (value) => `${value}`.padStart(2, "0");

console.log(`${two(Math.trunc(later / 60) % 24)}:${two(later % 60)}`);
