import { readInt } from "../../../shared/shared.js";

const visits = readInt();
const a = readInt();
const b = readInt();
const c = readInt();

if (visits === 1) {
  console.log(0);
} else {
  console.log(Math.min(a, b) + (visits - 2) * Math.min(a, b, c));
}
