import { Table, multiply, readTriple } from "../../../shared/shared.js";

const [size, degree, modulo] = readTriple();

function tuples() {
  if (modulo <= 0) {
    return 0;
  }

  const choose = new Table(size + 1, size + 1, 0);

  for (let row = 0; row <= size; row++) {
    choose.set(row, 0, 1 % modulo);

    for (let taken = 1; taken <= row; taken++) {
      const sum = choose.get(row - 1, taken - 1) + choose.get(row - 1, taken);

      choose.set(row, taken, sum % modulo);
    }
  }

  const ways = new Table(size + 1, degree + 1, 0);
  const inner = [0];

  ways.set(1, 0, 1 % modulo);
  inner.push(1 % modulo);

  for (let whole = 2; whole <= size; whole++) {
    for (let part = 1; part < whole; part++) {
      const places = choose.get(whole - 2, part - 1);
      const share = multiply(places, inner[part], modulo);

      for (let children = 1; children <= degree; children++) {
        const sum =
          ways.get(whole, children) +
          multiply(ways.get(whole - part, children - 1), share, modulo);

        ways.set(whole, children, sum % modulo);
      }
    }

    let sum = 0;

    for (let children = 0; children < degree; children++) {
      sum += ways.get(whole, children);
    }

    inner.push(sum % modulo);
  }

  let trees = 0;

  for (let above = 0; above < size; above++) {
    for (let up = 0; up <= degree; up++) {
      for (let down = 0; up + down <= degree; down++) {
        if (down !== 1) {
          const first = ways.get(above + 1, up);

          trees =
            (trees + multiply(first, ways.get(size - above, down), modulo)) %
            modulo;
        }
      }
    }
  }

  return multiply(multiply(2 * size, size - 1, modulo), trees, modulo);
}

console.log(tuples());
