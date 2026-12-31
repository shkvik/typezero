import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../shared/shared.js";

const [length, letters, modulo] = readTriple();

function losing() {
  if (modulo <= 0) {
    return 0;
  }

  const factorials = new Factorials(length, modulo);
  const bits = [];

  for (let bit = 1; bit <= length; bit *= 2) {
    if ((length & bit) !== 0) {
      bits.push(bit);
    }
  }

  const count = bits.length;
  const width = count + 1;
  const all = 1 << count;
  const cells = new Array(all * width).fill(0);
  const values = new Array(all).fill(0);
  const sizes = new Array(all).fill(0);
  const inverses = [0];

  for (let index = 1; index <= count; index++) {
    inverses.push(power(index, modulo - 2, modulo));
  }

  for (let mask = 0; mask < all; mask++) {
    if (mask > 0) {
      let last = 0;

      while (((mask >> last) & 1) === 0) {
        last++;
      }

      const before = mask & (mask - 1);

      values[mask] = values[before] + bits[last];
      sizes[mask] = sizes[before] + 1;
    }

    const value = values[mask];
    const share = factorials.arrange(value, value);

    cells[mask * width + sizes[mask]] = power(share, modulo - 2, modulo);
  }

  for (let bit = 0; bit < count; bit++) {
    for (let mask = 0; mask < all; mask++) {
      if (((mask >> bit) & 1) === 0) {
        continue;
      }

      const from = (mask ^ (1 << bit)) * width;
      const to = mask * width;

      for (let rank = 0; rank <= count; rank++) {
        cells[to + rank] = (cells[to + rank] + cells[from + rank]) % modulo;
      }
    }
  }

  let total = 0;

  for (let mask = 0; mask < all; mask++) {
    const own = [1];

    for (let rank = 1; rank <= count; rank++) {
      let sum = 0;

      for (let part = 1; part <= rank; part++) {
        const factor = letters * part - (rank - part);
        const near =
          multiply(
            cells[multiply(mask, width, modulo) + part],
            own[rank - part],
            modulo,
          ) % modulo;

        sum = (sum + multiply(factor, near, modulo)) % modulo;
      }

      own.push(multiply((sum + modulo) % modulo, inverses[rank], modulo));
    }

    const isEven = (count - sizes[mask]) % 2 === 0;

    total += isEven ? own[count] : modulo - own[count];
  }

  return multiply(total % modulo, factorials.of(length), modulo);
}

const all = power(letters, length, modulo);

if (modulo > 0) {
  console.log(length % 2 === 1 ? all : (all - losing() + modulo) % modulo);
}
