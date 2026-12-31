import { readInt } from "../../../shared/shared.js";

const shovels = readInt();
const most = 2 * shovels - 1;

function main() {
  let unit = 1;

  while (unit * 10 - 1 <= most) {
    unit *= 10;
  }

  let pairs = 0;

  if (unit === 1) {
    pairs = Math.trunc((shovels * (shovels - 1)) / 2);
  } else {
    for (let sum = unit - 1; sum <= most; sum += unit) {
      const high = Math.min(shovels, sum - 1);
      const low = Math.trunc(sum / 2) + 1;

      pairs += Math.max(0, high - low + 1);
    }
  }

  console.log(pairs);
}

main();
