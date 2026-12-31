import { readText } from "../../../shared/shared.js";

const counts = new Array(10).fill(0);

for (const digit of readText()) {
  counts["0123456789".indexOf(digit)] += 1;
}

const factorials = [1];

for (let index = 1; index <= 20; index++) {
  factorials.push(factorials[index - 1] * index);
}

function orders(taken) {
  let result = factorials[taken.reduce((sum, count) => sum + count, 0)];

  for (const count of taken) {
    result = Math.trunc(result / Math.max(1, factorials[count]));
  }

  return result;
}

function variants(taken, digit) {
  if (digit === 10) {
    const [noughts = 0, ...others] = taken;

    return noughts === 0
      ? orders(taken)
      : orders(taken) - orders([noughts - 1, ...others]);
  }

  if (counts[digit] === 0) {
    return variants([...taken, 0], digit + 1);
  }

  let total = 0;

  for (let count = 1; count <= counts[digit]; count++) {
    total += variants([...taken, count], digit + 1);
  }

  return total;
}

console.log(variants([], 0));
