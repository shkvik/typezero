import { readInt } from "../../shared/shared.js";

const floor = readInt();

function floorsToLucky() {
  let climbed = 1;

  while (!String(floor + climbed).includes("8")) {
    climbed++;
  }

  return climbed;
}

console.log(floorsToLucky());
