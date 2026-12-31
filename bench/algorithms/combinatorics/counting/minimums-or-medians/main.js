import { Factorials, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [half, actions] = readPair();
const left = half - actions;
const factorials = new Factorials(half + 1, kModulo);

function choose(all, taken) {
  return taken < 0 ? 0 : factorials.choose(all, taken);
}

function withPrefix() {
  let total = 0;
  let upper = left > 0 ? 1 : 0;
  let lower = 0;
  let bound = -1;

  for (let mins = 0; mins <= actions; mins++) {
    const least = Math.max(0, 2 * mins - actions);

    if (least >= left) {
      break;
    }

    while (bound < least - 1) {
      bound++;
      lower = (lower + choose(mins, bound)) % kModulo;
    }

    total = (total + upper - lower + kModulo) % kModulo;
    upper = (2 * upper - choose(mins, left - 1) + kModulo) % kModulo;
    lower = (2 * lower - choose(mins, bound) + kModulo) % kModulo;
  }

  return total;
}

function withoutPrefix() {
  if (actions < left) {
    return 0;
  }

  return left === 0 ? 1 : choose(Math.trunc((actions - left) / 2) + left, left);
}

console.log((withPrefix() + withoutPrefix()) % kModulo);
