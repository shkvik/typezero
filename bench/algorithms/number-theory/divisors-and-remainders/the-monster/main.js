import { readPair } from "../../../shared/shared.js";

const [a, b] = readPair();
const [c, d] = readPair();

function firstCommon() {
  const screams = new Set();

  for (let time = b; time <= 1000000; time += Math.max(1, a)) {
    screams.add(time);
  }
  for (let time = d; time <= 1000000; time += Math.max(1, c)) {
    if (screams.has(time)) {
      return time;
    }
  }

  return -1;
}

console.log(firstCommon());
