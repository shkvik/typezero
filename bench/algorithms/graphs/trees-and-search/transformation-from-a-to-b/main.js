import { readPair } from "../../../shared/shared.js";

const [start, goal] = readPair();
const steps = [goal];

function main() {
  let number = goal;

  while (number > start) {
    if (number % 2 === 0) {
      number = Math.trunc(number / 2);
    } else if (number % 10 === 1) {
      number = Math.trunc(number / 10);
    } else {
      break;
    }

    steps.push(number);
  }

  if (number === start) {
    steps.reverse();
    console.log("YES");
    console.log(steps.length);
    console.log(steps.join(" "));
  } else {
    console.log("NO");
  }
}

main();
