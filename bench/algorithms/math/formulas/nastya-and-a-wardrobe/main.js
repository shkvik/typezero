import { powerBig, readBigPair } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [dresses, months] = readBigPair();

function expected() {
  if (dresses === 0n) {
    return 0n;
  }

  const start = (2n * (dresses % kModulo) - 1n + kModulo) % kModulo;

  return (start * powerBig(2n, months, kModulo) + 1n) % kModulo;
}

console.log(String(expected()));
