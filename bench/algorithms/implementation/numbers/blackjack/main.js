import { readInt } from "../../../shared/shared.js";

const rest = readInt() - 10;

if (rest === 10) {
  console.log(15);
} else {
  console.log(rest >= 1 && rest <= 11 ? 4 : 0);
}
