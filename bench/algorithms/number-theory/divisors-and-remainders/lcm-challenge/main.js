import { readBigInt } from "../../../shared/shared.js";

const most = readBigInt();

if (most <= 2n) {
  console.log(String(most));
} else if (most % 2n === 1n) {
  console.log(String(most * (most - 1n) * (most - 2n)));
} else if (most % 3n !== 0n) {
  console.log(String(most * (most - 1n) * (most - 3n)));
} else {
  console.log(String((most - 1n) * (most - 2n) * (most - 3n)));
}
