import { readText } from "../../../shared/shared.js";

const time = readText();
const digits = time.length;

if (time === "0") {
  console.log(0);
} else if (time.lastIndexOf("1") === 0) {
  console.log(Math.trunc(digits / 2));
} else {
  console.log(Math.trunc((digits + 1) / 2));
}
