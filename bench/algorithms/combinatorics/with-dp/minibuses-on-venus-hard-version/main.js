import { powerBig, readBigTriple } from "../../../shared/shared.js";

const [digits, base, modulo] = readBigTriple();

function lucky() {
  if (modulo <= 0n || base <= 0n) {
    return 0n;
  }

  const share = powerBig(base, modulo - 2n, modulo);
  const sign = digits % 2n === 0n ? 1n : -1n;
  const all = powerBig(base, digits, modulo);
  const turn = (((2n - (digits % base)) % base) + base) % base;
  let total = 0n;

  if (base % 2n === 1n) {
    const whole = powerBig(base - 1n, digits, modulo);

    for (let half = 0n; half < base; half++) {
      const extra = (turn * half) % base === 0n ? base - 1n : -1n;

      total += whole + sign * extra;
    }
  } else {
    const whole = powerBig(base - 2n, digits, modulo);
    const twos = sign * powerBig(2n, digits, modulo);
    const middle = base / 2n;

    if (middle > 0n) {
      for (let half = 0n; half < middle; half++) {
        const extra = (turn * half) % middle === 0n ? middle - 1n : -1n;

        total = (total + whole + twos * extra + all) % modulo;
      }
    }
  }

  const missed = ((((total % modulo) + modulo) % modulo) * share) % modulo;

  return (all - missed + modulo) % modulo;
}

console.log(String(lucky()));
