import { readText } from "../../shared/shared.js";

const [hours, minutes] = readText()
  .split(":")
  .map((part) => Number(part));
const start = (hours ?? 0) * 60 + (minutes ?? 0);

for (let slept = 0; ; slept++) {
  const now = (start + slept) % 1440;
  const hour = String(Math.trunc(now / 60)).padStart(2, "0");
  const minute = String(now % 60).padStart(2, "0");

  if (hour === minute.split("").reverse().join("")) {
    console.log(slept);
    break;
  }
}
