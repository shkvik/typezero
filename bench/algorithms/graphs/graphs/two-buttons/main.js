import { readPair } from "../../../shared/shared.js";

const [start, goal] = readPair();

function main() {
  let number = goal;
  let clicks = 0;

  while (number > start) {
    number = number % 2 === 0 ? Math.trunc(number / 2) : number + 1;
    clicks++;
  }

  console.log(clicks + start - number);
}

main();
