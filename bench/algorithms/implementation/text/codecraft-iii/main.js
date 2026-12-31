import { readInt, readText } from "../../../shared/shared.js";

const months = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];
const now = months.indexOf(readText());

console.log(months[(now + readInt()) % 12]);
