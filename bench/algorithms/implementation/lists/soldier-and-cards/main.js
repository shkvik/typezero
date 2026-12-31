import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const first = readInts().slice(1);
const second = readInts().slice(1);

function main() {
  let fights = 0;

  while (first.length > 0 && second.length > 0 && fights < 100000) {
    const one = first.shift() ?? 0;
    const other = second.shift() ?? 0;

    fights++;

    if (one > other) {
      first.push(other);
      first.push(one);
    } else {
      second.push(one);
      second.push(other);
    }
  }

  if (first.length > 0 && second.length > 0) {
    console.log(-1);
  } else {
    console.log(`${fights} ${first.length > 0 ? 1 : 2}`);
  }
}

main();
