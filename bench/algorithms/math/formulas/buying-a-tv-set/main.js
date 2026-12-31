import { minBig, readBigInts } from "../../../shared/shared.js";

const [width = 0n, height = 0n, x = 1n, y = 1n] = readBigInts();

function gcd(first, second) {
  if (second === 0n) {
    return first;
  }

  return gcd(second, first % second);
}

function variants() {
  const common = gcd(x, y);
  if (common === 0n) {
    return 0n;
  }

  const across = x / common;
  const down = y / common;

  return across === 0n || down === 0n
    ? 0n
    : minBig(width / across, height / down);
}

console.log(String(variants()));
