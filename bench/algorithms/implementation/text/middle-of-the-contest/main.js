import { readText } from "../../../shared/shared.js";

function minutes() {
  const [hours = 0, rest = 0] = readText()
    .split(":")
    .map((part) => Number(part));

  return hours * 60 + rest;
}

const start = minutes();
const middle = Math.trunc((start + minutes()) / 2);
const pad = (value) => String(value).padStart(2, "0");

console.log(`${pad(Math.trunc(middle / 60))}:${pad(middle % 60)}`);
