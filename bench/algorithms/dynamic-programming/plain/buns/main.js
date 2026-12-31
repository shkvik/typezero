import { readInts } from "../../../shared/shared.js";

const input = readInts();
const dough = input[0];
const kinds = input[1];
const earned = new Array(dough + 1).fill(0);

function bake(weight, price, most) {
  for (let bun = 0; bun < Math.min(most, dough); bun++) {
    for (let left = dough; left >= weight; left--) {
      earned[left] = Math.max(earned[left], earned[left - weight] + price);
    }
  }
}

bake(input[2], input[3], dough);

for (let kind = 0; kind < kinds; kind++) {
  const stuffing = readInts();
  const most = Math.trunc(stuffing[0] / Math.max(1, stuffing[1]));

  bake(stuffing[2], stuffing[3], most);
}

console.log(earned[dough]);
