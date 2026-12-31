import { readPair } from "../../../shared/shared.js";

const [sum, count] = readPair();

function largest(least) {
  let best = 0;

  for (let factor = 1; factor * factor <= sum; factor++) {
    if (sum % factor === 0) {
      const other = Math.trunc(sum / factor);

      if (other >= least) {
        best = Math.max(best, factor);
      }

      if (factor >= least) {
        best = Math.max(best, other);
      }
    }
  }

  return best;
}

const least = count < 200000 ? Math.trunc((count * (count + 1)) / 2) : sum + 1;
const divisor = largest(least);

if (divisor === 0) {
  console.log(-1);
} else {
  const numbers = [];

  for (let index = 1; index < count; index++) {
    numbers.push(index * divisor);
  }

  numbers.push(sum - Math.trunc((divisor * count * (count - 1)) / 2));
  console.log(numbers.join(" "));
}
