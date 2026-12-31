import { readPair } from "../../../shared/shared.js";

const [taken, top] = readPair();

function isFree(branch) {
  for (let factor = 2; factor <= taken && factor * factor <= branch; factor++) {
    if (branch % factor === 0) {
      return false;
    }
  }

  return true;
}

function main() {
  let branch = top;

  while (branch > taken && !isFree(branch)) {
    branch--;
  }

  console.log(branch > taken ? branch : -1);
}

main();
