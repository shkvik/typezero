import { Factorials, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;

function beautiful(zeros, ones, wanted) {
  if (ones === 0) {
    return (zeros - 1) % 2 === wanted ? 1 : 0;
  }

  const factorials = new Factorials(zeros + ones, kModulo);
  let count = 0;

  for (let leading = 0; leading <= zeros; leading++) {
    const rest = zeros - leading + ones - 1;
    const result = (leading + (rest === 0 ? 1 : 0)) % 2;

    if (result === wanted) {
      count = (count + factorials.choose(rest, ones - 1)) % kModulo;
    }
  }

  return count;
}

const [zeros, ones, wanted] = readTriple();

console.log(beautiful(zeros, ones, wanted));
