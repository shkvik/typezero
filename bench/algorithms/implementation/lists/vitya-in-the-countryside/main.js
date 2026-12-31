import { readInt, readInts } from "../../../shared/shared.js";

const days = readInt();
const sizes = readInts();
const last = sizes[days - 1];

if (last === 15) {
  console.log("DOWN");
} else if (last === 0) {
  console.log("UP");
} else if (days === 1) {
  console.log(-1);
} else {
  console.log(last > sizes[days - 2] ? "UP" : "DOWN");
}
