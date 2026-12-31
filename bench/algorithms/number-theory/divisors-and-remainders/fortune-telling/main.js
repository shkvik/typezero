import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const petals = readInts();
const total = petals.reduce((sum, value) => sum + value, 0);
const odd = petals.filter((value) => value % 2 === 1).sort((a, b) => a - b);
const [smallest] = odd;

if (total % 2 === 1) {
  console.log(total);
} else {
  console.log(smallest === undefined ? 0 : total - smallest);
}
