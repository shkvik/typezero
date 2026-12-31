import { maxBig, readBigInt } from "../../../shared/shared.js";

const people = readBigInt();
const values = [];

function value(step) {
  const touched = people / maxBig(1n, step);

  return (touched * (2n + (touched - 1n) * step)) / 2n;
}

for (let step = 1n; step * step <= people; step++) {
  if (people % step === 0n) {
    values.push(value(step));

    if (step * step !== people) {
      values.push(value(people / step));
    }
  }
}

values.sort((a, b) => Number(a - b));
console.log(values.join(" "));
