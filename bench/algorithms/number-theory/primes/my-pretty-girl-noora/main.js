import { maxBig, readBigTriple } from "../../../shared/shared.js";

const kModulo = 1000000007n;

function smallestFactors(size) {
  const factors = new Array(Number(size + 1n)).fill(0n);

  for (let prime = 2n; prime <= size; prime++) {
    if ((factors[prime] ?? 0) !== 0n) {
      continue;
    }

    if (prime >= 0 && prime < factors.length) {
      factors[prime] = prime;
    }

    for (let place = prime * prime; place <= size; place += prime) {
      if ((factors[place] ?? 0) === 0n) {
        if (place >= 0 && place < factors.length) {
          factors[place] = prime;
        }
      }
    }
  }

  return factors;
}

function solve(factor, from, to) {
  const factors = smallestFactors(to);
  const best = [0n, 0n];
  let total = 0n;
  let power = 1n;

  for (let girls = 2n; girls <= to; girls++) {
    const group = maxBig(1n, factors[girls] ?? 0);
    const next = girls / group;
    const compared = ((girls * (group - 1n)) / 2n) % kModulo;

    best.push((compared + (best[next] ?? 0)) % kModulo);

    if (girls >= from) {
      total = (total + power * (best[girls] ?? 0)) % kModulo;
      power = (power * factor) % kModulo;
    }
  }

  return total;
}

const [factor, from, to] = readBigTriple();

console.log(String(solve(factor, from, to)));
