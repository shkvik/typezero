import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const [size, modulo] = readPair();

function pairs() {
  if (modulo <= 0) {
    return 0;
  }

  const factorials = new Factorials(size, modulo);
  const all = factorials.of(size);
  const inverses = [1];
  let total = 0;

  for (let index = 1; index <= size; index++) {
    const inverse = power(index, modulo - 2, modulo);

    inverses.push(multiply(inverses[index - 1], inverse, modulo));
  }

  const longPowers = [1];

  for (let index = 1; index <= size; index++) {
    longPowers.push(multiply(longPowers[index - 1], size - 1, modulo));
  }

  for (let paths = 1; paths < size; paths++) {
    let alone = 1;

    for (let single = 0; single < paths; single++) {
      const long = paths - single;
      const rest = size - single;

      if (rest >= 2 * long) {
        const orders = multiply(inverses[single], inverses[long], modulo);
        const cuts = factorials.choose(rest - long - 1, long - 1);
        const goals = multiply(alone, longPowers[long], modulo);

        total =
          (total + multiply(multiply(orders, cuts, modulo), goals, modulo)) %
          modulo;
      }

      alone = multiply(alone, size - paths, modulo);
    }
  }

  return multiply(total, all, modulo);
}

console.log(pairs());
