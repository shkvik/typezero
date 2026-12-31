import { power, readInt } from "../../../shared/shared.js";

const length = readInt();

if (length < 3) {
  console.log(-1);
} else if (length === 3) {
  console.log(210);
} else {
  const rest = 210 - power(10, length - 1, 210);
  const tail = `${rest}`.padStart(3, "0");

  console.log(`1${"0".repeat(Math.max(0, length - 4))}${tail}`);
}
