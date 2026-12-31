import { multiply, readInts } from "../../../shared/shared.js";

const [size = 0, steps = 0, base = 0, modulo = 1] = readInts();

function transformed() {
  if (modulo <= 0) {
    return [];
  }

  const powers = [1];

  for (
    let value = base % modulo;
    value !== 1;
    value = multiply(value, base, modulo)
  ) {
    powers.push(value);
  }

  const order = powers.length;

  if (order <= 0) {
    return [];
  }

  const inverses = [0, 1];

  for (let index = 2; index <= size; index++) {
    const inverse =
      (order - Math.trunc(order / index)) * inverses[order % index];

    inverses.push(inverse % order);
  }

  const result = [];
  let choose = 1;
  let exponent = 0;

  for (let index = 0; index < size; index++) {
    exponent = (exponent + choose) % order;
    result.push(powers[exponent]);
    choose = (choose * Math.max(0, steps - index)) % order;
    choose = (choose * inverses[index + 1]) % order;
  }

  result.reverse();

  return result;
}

console.log(transformed().join(" "));
