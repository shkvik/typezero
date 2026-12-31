import { readPair } from "../../../shared/shared.js";

const [start, apple] = readPair();
const [up, down] = readPair();
const left = apple - start - 8 * up;

if (left <= 0) {
  console.log(0);
} else if (up <= down) {
  console.log(-1);
} else {
  const day = 12 * (up - down);

  console.log(Math.trunc((left + day - 1) / Math.max(1, day)));
}
