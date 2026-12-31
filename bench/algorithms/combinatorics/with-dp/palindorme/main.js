import { Table, multiply, readTriple } from "../../../shared/shared.js";

const [length, bits, modulo] = readTriple();

function good() {
  if (modulo <= 0) {
    return 0;
  }

  const most = Math.max(length, bits) + 1;
  const choose = new Table(most + 1, most + 1, 0);
  const twos = [1];

  for (let index = 1; index <= most * most; index++) {
    twos.push((twos[index - 1] * 2) % modulo);
  }

  for (let row = 0; row <= most; row++) {
    choose.set(row, 0, 1);

    for (let taken = 1; taken <= row; taken++) {
      const sum = choose.get(row - 1, taken - 1) + choose.get(row - 1, taken);

      choose.set(row, taken, sum % modulo);
    }
  }

  const distinct = new Table(length + 1, bits + 1, 0);
  const all = new Table(length + 1, bits + 1, 0);

  for (let size = 0; size <= length; size++) {
    for (let used = 0; used <= bits; used++) {
      let distinctSum = 0;
      let allSum = 0;

      for (let part = 0; part <= used; part++) {
        const ways = choose.get(used, part);
        const sign = (used - part) % 2 === 0 ? ways : modulo - ways;
        let falling = 1;

        for (let index = 0; index < size; index++) {
          const factor = (twos[part] - 1 - index + modulo) % modulo;

          falling = multiply(falling, factor, modulo);
        }

        distinctSum = (distinctSum + multiply(sign, falling, modulo)) % modulo;
        allSum =
          (allSum +
            multiply(sign, twos[multiply(part, size, modulo)], modulo)) %
          modulo;
      }

      distinct.set(size, used, distinctSum);
      all.set(size, used, allSum);
    }
  }

  const strong = new Table(length + 1, bits + 1, 0);

  const extended = (size, used, inner) => {
    let sum = 0;

    for (let part = 0; part < used; part++) {
      const first = multiply(
        strong.get(inner, part),
        choose.get(used, part),
        modulo,
      );
      const second = multiply(
        twos[multiply(part, size - inner, modulo)],
        distinct.get(size - inner, used - part),
        modulo,
      );

      sum = (sum + multiply(first, second, modulo)) % modulo;
    }

    return multiply(sum, choose.get(size, inner), modulo);
  };

  for (let size = 0; size <= length; size++) {
    for (let used = 0; used <= bits; used++) {
      let bad = 0;

      for (let inner = 0; inner < size; inner++) {
        bad += extended(size, used, inner);
      }

      const value = (all.get(size, used) - (bad % modulo) + modulo) % modulo;

      strong.set(size, used, value);
    }
  }

  let total = 0;

  for (let used = 0; used <= bits; used++) {
    const single = length % 2 === 1 ? extended(length, used, length - 1) : 0;
    const count = (strong.get(length, used) + single) % modulo;

    total = (total + multiply(count, choose.get(bits, used), modulo)) % modulo;
  }

  return total;
}

console.log(good());
