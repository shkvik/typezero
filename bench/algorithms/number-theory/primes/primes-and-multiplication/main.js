import { powerBig, readBigPair } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [number, most] = readBigPair();

function share(prime) {
  let count = 0n;

  for (let left = most; left > 0n && prime > 1n;) {
    left /= prime;
    count += left;
  }

  return powerBig(prime, count, kModulo);
}

function main() {
  let rest = number;
  let answer = 1n;

  for (let factor = 2n; factor * factor <= rest; factor++) {
    if (rest % factor === 0n) {
      answer = (answer * share(factor)) % kModulo;

      while (rest % factor === 0n) {
        rest /= factor;
      }
    }
  }

  if (rest > 1n) {
    answer = (answer * share(rest)) % kModulo;
  }

  console.log(String(answer));
}

main();
