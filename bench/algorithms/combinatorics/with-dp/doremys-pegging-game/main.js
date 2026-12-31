import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const [pegs, modulo] = readPair();

function games() {
  if (modulo <= 0) {
    return 0;
  }

  const factorials = new Factorials(pegs, modulo);
  const half = Math.trunc(pegs / 2);
  let total = 0;

  for (let run = half; run <= 2 * half - 1; run++) {
    const free = Math.max(0, pegs - run - 2);

    for (let removed = 0; removed <= free; removed++) {
      const others = factorials.choose(free, removed);
      const orders = factorials.of(run - 1 + removed);

      total =
        (total +
          multiply(multiply(others, orders, modulo), 2 * half - run, modulo)) %
        modulo;
    }
  }

  return multiply(total, pegs, modulo);
}

console.log(games());
