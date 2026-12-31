import { readInt } from "../../../shared/shared.js";

const year = readInt();

function main() {
  let unit = 1;

  while (unit * 10 <= year) {
    unit *= 10;
  }

  if (unit > 0) {
    console.log((Math.trunc(year / unit) + 1) * unit - year);
  }
}

main();
