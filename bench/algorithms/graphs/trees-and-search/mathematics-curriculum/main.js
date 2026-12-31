import { Table, multiply, readInts } from "../../../shared/shared.js";

const [size = 1, depth = 1, wanted = 1, modulo = 1] = readInts();
const width = Math.trunc(size / 2) + 2;

function permutations() {
  if (modulo <= 0 || wanted >= width) {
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

  let ways = new Table(size + 1, width, 0);
  let factorial = 1 % modulo;

  ways.set(0, 0, factorial);

  for (let length = 1; length <= size; length++) {
    factorial = multiply(factorial, length, modulo);
    ways.set(length, 1, factorial);
  }

  for (let level = 2; level <= depth; level++) {
    const next = new Table(size + 1, width, 0);

    next.set(0, 0, 1 % modulo);

    for (let length = 1; length <= size; length++) {
      for (let left = 0; left < length; left++) {
        const right = length - 1 - left;
        const orders = choose.get(length - 1, left);

        for (let some = 0; some <= Math.trunc((left + 1) / 2); some++) {
          const first = multiply(ways.get(left, some), orders, modulo);

          if (first === 0) {
            continue;
          }

          const most = Math.min(Math.trunc((right + 1) / 2), width - 1 - some);

          for (let other = 0; other <= most; other++) {
            const product = multiply(first, ways.get(right, other), modulo);

            next.add(length, some + other, product);
          }
        }
      }

      for (let count = 0; count < width; count++) {
        next.set(length, count, next.get(length, count) % modulo);
      }
    }

    ways = next;
  }

  return ways.get(size, wanted) % modulo;
}

console.log(permutations());
