import { Table, multiply, power, readTriple } from "../../../shared/shared.js";

const [size, degree, modulo] = readTriple();

function trees() {
  if (modulo <= 0) {
    return 0;
  }

  if (size <= 2) {
    return 1;
  }

  const inverses = [0, 1];

  for (let index = 2; index <= degree; index++) {
    inverses.push(power(index, modulo - 2, modulo));
  }

  const repeated = (kinds, times) => {
    let ways = 1;

    for (let index = 0; index < times; index++) {
      const next = multiply(ways, (kinds + index) % modulo, modulo);

      ways = multiply(next, inverses[index + 1], modulo);
    }

    return ways;
  };
  const ways = new Table(size + 1, degree + 1, 0);
  const most = Math.trunc((size - 1) / 2);

  ways.set(1, 0, 1);

  for (let part = 1; part <= most; part++) {
    const kinds = part === 1 ? 1 : ways.get(part, degree - 1);

    if (kinds === 0) {
      continue;
    }

    const chosen = [];

    for (let times = 0; times <= degree; times++) {
      chosen.push(repeated(kinds, times));
    }

    for (let whole = size; whole > part; whole--) {
      for (let children = degree; children >= 1; children--) {
        let sum = ways.get(whole, children);

        for (let times = 1; times <= children; times++) {
          if (times * part >= whole) {
            break;
          }

          const rest = ways.get(whole - times * part, children - times);

          sum = (sum + multiply(rest, chosen[times], modulo)) % modulo;
        }

        ways.set(whole, children, sum);
      }
    }
  }

  let total = ways.get(size, degree);

  if (size % 2 === 0) {
    total += repeated(ways.get(Math.trunc(size / 2), degree - 1), 2);
  }

  return total % modulo;
}

console.log(trees());
