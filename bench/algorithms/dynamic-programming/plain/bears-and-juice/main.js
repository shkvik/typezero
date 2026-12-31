import { readTriple } from "../../../shared/shared.js";

const [bears, places, scenarios] = readTriple();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

/** The ways to choose some of the bears modulo 2^32: the divisors are taken out before. */
function choices(taken) {
  const factors = Array.from({ length: taken }, (_, index) => bears - index);

  for (let divisor = 2; divisor <= taken; divisor++) {
    let rest = divisor;

    for (const [index, factor] of factors.entries()) {
      const own = common(factor, rest);

      factors[index] = factor / own;
      rest /= own;
    }
  }

  return factors.reduce((value, factor) => Math.imul(value, factor), 1);
}

const ways = Array.from({ length: Math.min(places, bears - 1) + 1 }, (_, taken) => choices(taken));
let answer = 0;

for (let nights = 1; nights <= scenarios; nights++) {
  let barrels = 0;

  for (let taken = ways.length - 1; taken >= 0; taken--) {
    barrels = (Math.imul(barrels, nights) + ways[taken]) | 0;
  }

  answer ^= Math.imul(barrels, nights);
}

console.log(answer >>> 0);
