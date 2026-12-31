import { readText } from "../../shared/shared.js";

function readDay() {
  const [year = 0, month = 1, day = 1] = readText()
    .split(":")
    .map((part) => Number(part));

  return Math.trunc(Date.UTC(year, month - 1, day) / 86400000);
}

console.log(Math.abs(readDay() - readDay()));
