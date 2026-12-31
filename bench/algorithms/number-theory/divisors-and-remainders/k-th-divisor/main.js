import { readPair } from "../../../shared/shared.js";

function divisorsOf(value) {
  const small = [];
  const large = [];

  for (let divisor = 1; divisor * divisor <= value; divisor++) {
    if (value % divisor === 0) {
      small.push(divisor);

      if (divisor * divisor !== value) {
        large.push(Math.trunc(value / divisor));
      }
    }
  }

  return [...small, ...large.reverse()];
}

const [value, place] = readPair();

console.log(divisorsOf(value).at(place - 1) ?? -1);
