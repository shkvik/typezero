import { readInts } from "../../../shared/shared.js";

const [length, ...pieces] = readInts();
const size = length ?? 0;
const most = new Array(size + 1).fill(-1);

most[0] = 0;

for (let place = 1; place <= size; place++) {
  for (const piece of pieces) {
    if (place >= piece && most[place - piece] >= 0) {
      most[place] = Math.max(most[place], most[place - piece] + 1);
    }
  }
}

console.log(most[size]);
