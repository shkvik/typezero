import { readInts } from "../../../shared/shared.js";

const [a = 0, b = 0, m = 1, start = 0] = readInts();
const places = new Array(m).fill(-1);

function main() {
  let value = start;
  let step = 0;

  while (m > 0 && places[value] < 0) {
    places[value] = step;
    value = (a * value + b) % m;
    step++;
  }

  console.log(step - places[value]);
}

main();
