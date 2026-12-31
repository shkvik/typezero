import { readPair } from "../../../shared/shared.js";

const [height, seconds] = readPair();
const whole = 1 << height;

function main() {
  let level = [seconds * whole];
  let full = 0;

  for (let row = 0; row < height; row++) {
    const next = new Array(row + 2).fill(0);

    for (const [index, amount] of level.entries()) {
      if (amount >= whole) {
        const rest = Math.trunc((amount - whole) / 2);

        full++;
        next[index] += rest;
        next[index + 1] += rest;
      }
    }

    level = next;
  }

  console.log(full);
}

main();
