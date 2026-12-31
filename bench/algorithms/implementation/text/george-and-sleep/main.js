import { readText } from "../../../shared/shared.js";

function minutes() {
  const [hours = 0, rest = 0] = readText()
    .split(":")
    .map((part) => Number(part));

  return hours * 60 + rest;
}

const now = minutes();
const time = (now - minutes() + 1440) % 1440;
const pad = (value) => String(value).padStart(2, "0");

console.log(`${pad(Math.trunc(time / 60))}:${pad(time % 60)}`);
