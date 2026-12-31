import { readInt } from "../../shared/shared.js";

const least = readInt();
const lucky = [];

function extend(value, fours, sevens) {
  if (fours === sevens && value >= least) {
    lucky.push(value);
  }

  if (fours < 5) {
    extend(value * 10 + 4, fours + 1, sevens);
  }

  if (sevens < 5) {
    extend(value * 10 + 7, fours, sevens + 1);
  }
}

extend(0, 0, 0);
console.log(Math.min(7777744444, ...lucky));
