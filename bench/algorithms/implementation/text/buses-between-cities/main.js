import { readPair, readText } from "../../../shared/shared.js";

const [, travel] = readPair();
const [step, back] = readPair();
const [hours = 0, minutes = 0] = readText()
  .split(":")
  .map((part) => Number(part));
const start = hours * 60 + minutes;

function main() {
  let met = 0;

  for (let time = 300; time < 1440; time += Math.max(1, step)) {
    if (time < start + travel && time + back > start) {
      met++;
    }
  }

  console.log(met);
}

main();
