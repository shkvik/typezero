import { readText } from "../../../shared/shared.js";

const days = [
  "monday",
  "tuesday",
  "wednesday",
  "thursday",
  "friday",
  "saturday",
  "sunday",
];
const from = days.indexOf(readText());
const to = days.indexOf(readText());
const gap = (to - from + 7) % 7;

console.log(gap === 0 || gap === 2 || gap === 3 ? "YES" : "NO");
