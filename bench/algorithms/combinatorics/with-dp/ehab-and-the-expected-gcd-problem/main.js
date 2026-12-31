import { Table, multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const size = readInt();

function main() {
  let power2 = 0;

  while (2 << power2 <= size) {
    power2++;
  }

  const multiples = (twos, threes) =>
    Math.trunc(size / Math.max(1, (1 << twos) * (threes === 1 ? 3 : 1)));
  let ways = new Table(power2 + 1, 2, 0);

  ways.set(power2, 0, 1);

  if (power2 > 0 && 3 << (power2 - 1) <= size) {
    ways.set(power2 - 1, 1, 1);
  }

  for (let place = 1; place < size; place++) {
    const next = new Table(power2 + 1, 2, 0);

    for (let twos = 0; twos <= power2; twos++) {
      for (let threes = 0; threes < 2; threes++) {
        const own = multiples(twos, threes);
        let sum = multiply(
          ways.get(twos, threes),
          Math.max(0, own - place),
          kModulo,
        );

        if (twos < power2) {
          const wider = own - multiples(twos + 1, threes);

          sum += multiply(ways.get(twos + 1, threes), wider, kModulo);
        }

        if (threes === 0) {
          sum += multiply(ways.get(twos, 1), own - multiples(twos, 1), kModulo);
        }

        next.set(twos, threes, sum % kModulo);
      }
    }

    ways = next;
  }

  console.log(ways.get(0, 0));
}

main();
