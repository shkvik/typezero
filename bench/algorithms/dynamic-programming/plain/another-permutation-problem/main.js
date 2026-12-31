import { readInt } from "../../../shared/shared.js";

function costOf(size, start) {
  let sum = 0;
  let most = 0;

  for (let place = 1; place <= size; place++) {
    const value = place < start ? place : size + start - place;
    const product = value * place;

    sum += product;
    most = Math.max(most, product);
  }

  return sum - most;
}

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const size = readInt();
  const costs = Array.from({ length: size }, (_, start) =>
    costOf(size, start + 1),
  );

  console.log(Math.max(0, ...costs));
}
