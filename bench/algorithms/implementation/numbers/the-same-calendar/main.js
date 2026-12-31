import { readInt } from "../../../shared/shared.js";

const isLeap = (year) =>
  year % 400 === 0 || (year % 4 === 0 && year % 100 !== 0);
const start = readInt();

function main() {
  let year = start;
  let shift = 0;

  while (year === start || shift !== 0 || isLeap(year) !== isLeap(start)) {
    shift = (shift + (isLeap(year) ? 2 : 1)) % 7;
    year++;
  }

  console.log(year);
}

main();
