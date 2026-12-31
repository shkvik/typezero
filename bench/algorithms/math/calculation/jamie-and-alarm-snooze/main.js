import { readInt, readPair } from "../../../shared/shared.js";

const step = readInt();
const [hours, minutes] = readPair();

function main() {
  let time = hours * 60 + minutes;
  let presses = 0;

  while (Math.trunc(time / 60) % 10 !== 7 && (time % 60) % 10 !== 7) {
    time = (time - step + 1440) % 1440;
    presses++;
  }

  console.log(presses);
}

main();
