import { readInts } from "../../../shared/shared.js";

const [tabs = 1, cursor = 1, left = 1, right = 1] = readInts();
const toLeft = Math.abs(cursor - left);
const toRight = Math.abs(cursor - right);

if (left === 1 && right === tabs) {
  console.log(0);
} else if (left === 1) {
  console.log(toRight + 1);
} else if (right === tabs) {
  console.log(toLeft + 1);
} else {
  console.log(Math.min(toLeft, toRight) + right - left + 2);
}
