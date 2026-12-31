import { Table, multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, values, most] = readTriple();
const choose = new Table(size + 1, size + 1, 0);

for (let row = 0; row <= size; row++) {
  choose.set(row, 0, 1);

  for (let taken = 1; taken <= row; taken++) {
    const sum = choose.get(row - 1, taken - 1) + choose.get(row - 1, taken);

    choose.set(row, taken, Math.min(most + 1, sum));
  }
}

const slotsMost = Math.trunc(size / 2) + 1;
const stride = (slotsMost + 1) * (most + 1);

function great() {
  let total = 0;
  let ways = new Array((size + 1) * stride).fill(0);

  for (let count = 1; 2 * count <= size; count++) {
    ways[count * stride + count * (most + 1) + 1] = 1;
  }

  for (let level = 1; level < values; level++) {
    const next = new Array((size + 1) * stride).fill(0);
    let isEmpty = true;

    for (let used = 1; used <= size; used++) {
      for (let slots = 1; used + slots <= size && slots <= slotsMost; slots++) {
        for (let orders = 1; orders <= most; orders++) {
          const count = ways[used * stride + slots * (most + 1) + orders];

          if (count === 0) {
            continue;
          }

          for (let added = slots; used + added <= size; added++) {
            const product = orders * choose.get(added - 1, slots - 1);
            const left = added - slots;

            if (product > most) {
              break;
            }

            if (left === 0) {
              total =
                (total + multiply(count, values - level, kModulo)) % kModulo;
              continue;
            }

            if (left > slotsMost) {
              break;
            }

            const cell = (used + added) * stride + left * (most + 1) + product;

            next[cell] = (next[cell] + count) % kModulo;
            isEmpty = false;
          }
        }
      }
    }

    if (isEmpty) {
      break;
    }

    ways = next;
  }

  return total;
}

console.log(great());
