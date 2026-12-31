import { Table, multiply, power, readPair } from "../../../shared/shared.js";

function countWith(size, smallest, modulo) {
  if (modulo <= 0) {
    return 0;
  }

  const inverses = [1];

  for (let index = 1; index <= size; index++) {
    const before = inverses[index - 1] ?? 1;

    inverses.push(multiply(before, power(index, modulo - 2, modulo), modulo));
  }

  let ways = new Table(size + 1, smallest + 1, 0);

  for (let taken = 1; taken <= Math.min(size, smallest); taken++) {
    ways.set(taken, 0, inverses[taken] ?? 0);
  }

  for (let value = smallest + 1; value <= size + 1; value++) {
    const extra = value - smallest;
    const next = new Table(size + 1, smallest + 1, 0);

    for (let count = 1; count <= size; count++) {
      for (let sum = 0; sum <= smallest; sum++) {
        const way = ways.get(count, sum);
        if (way === 0) {
          continue;
        }

        next.set(count, sum, (next.get(count, sum) + way) % modulo);

        for (let taken = 1; count + taken <= size; taken++) {
          const total = sum + taken * extra;
          const all = count + taken;

          if (total > smallest || total > smallest * (value - all)) {
            break;
          }

          const added = multiply(way, inverses[taken] ?? 0, modulo);

          next.set(all, total, (next.get(all, total) + added) % modulo);
        }
      }
    }

    ways = next;
  }

  let result = 0;

  for (let sum = 0; sum <= smallest; sum++) {
    result += ways.get(size, sum);
  }

  return result % modulo;
}

function solve(size, modulo) {
  if (modulo <= 0) {
    return 0;
  }

  let total = 0;

  for (let smallest = 1; smallest <= size; smallest++) {
    const rest = size - smallest;

    if (Math.trunc((rest * (rest + 1)) / 2) <= smallest) {
      total += countWith(size, smallest, modulo);
    }
  }

  for (let index = 1; index <= size; index++) {
    total = multiply(total, index, modulo);
  }

  return (total + 1) % modulo;
}

const [size, modulo] = readPair();

console.log(solve(size, modulo));
