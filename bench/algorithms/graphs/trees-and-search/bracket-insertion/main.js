import { Factorials, multiply, power, readPair } from "../../../shared/shared.js";

const MODULO = 998244353;
const [steps, share] = readPair();
const tenth = power(10000, MODULO - 2, MODULO);
const up = multiply(share, tenth, MODULO);
const down = multiply(10000 - share, tenth, MODULO);
const factorials = new Factorials(steps, MODULO);
/** The chances of a good row and of a pair of them after so many steps, by the balance before. */
const good = [];
const pairs = [];

for (let count = 0; count <= steps; count++) {
  const chosen = Array.from({ length: count + 1 }, (_, part) => factorials.choose(count, part));
  const before = Array.from({ length: count }, (_, part) => factorials.choose(count - 1, part));

  good.push(new Array(steps + 2).fill(0));
  pairs.push(new Array(steps + 2).fill(0));

  for (let balance = 0; balance + count <= steps; balance++) {
    let own = count === 0 ? 1 : 0;

    for (let part = 0; part < count; part++) {
      const higher = multiply(up, good[part][balance + 1], MODULO);
      const lower = balance > 0 ? multiply(down, good[part][balance - 1], MODULO) : 0;
      const rest = multiply(before[part], pairs[count - 1 - part][balance], MODULO);

      own += multiply((higher + lower) % MODULO, rest, MODULO);
    }

    good[count][balance] = own % MODULO;

    let both = 0;

    for (let part = 0; part <= count; part++) {
      const first = multiply(chosen[part], good[part][balance], MODULO);

      both += multiply(first, good[count - part][balance], MODULO);
    }

    pairs[count][balance] = both % MODULO;
  }
}

let all = 1;

for (let count = 1; count <= steps; count++) {
  all = multiply(all, 2 * count - 1, MODULO);
}

console.log(multiply(good[steps][0], power(all, MODULO - 2, MODULO), MODULO));
