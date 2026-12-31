import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const [size, modulo] = readPair();

function operations() {
  if (modulo <= 0) {
    return 0;
  }

  const factorials = new Factorials(3 * size, modulo);
  const one = factorials.of(size);
  const two = factorials.of(2 * size);
  const all = factorials.of(3 * size);
  const side = multiply(
    multiply(factorials.choose(2 * size, size), one, modulo),
    two,
    modulo,
  );
  const cube = multiply(multiply(one, one, modulo), one, modulo);
  let both = 0;

  for (let middle = 0; middle <= size; middle++) {
    const chosen = factorials.choose(size, middle);
    const small = multiply(chosen, chosen, modulo);

    both =
      (both +
        multiply(small, factorials.choose(2 * size - middle, size), modulo)) %
      modulo;
  }

  const second = 2 * side - multiply(both, cube, modulo);
  const first = 2 * two - one;
  const total = (3 * all - second - first - 1) % modulo;

  return (total + modulo) % modulo;
}

console.log(operations());
