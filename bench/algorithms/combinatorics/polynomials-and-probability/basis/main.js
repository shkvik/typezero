import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [length, colors] = readPair();
const shares = [1];

for (let index = 1; index <= length; index++) {
  const own = power(index, kModulo - 2, kModulo);

  shares.push(multiply(shares[index - 1], own, kModulo));
}

const sums = [];
function patterns(size) {
  const most = Math.min(size, colors);
  let total = 0;

  for (let used = 1; used <= most; used++) {
    const own = multiply(power(used, size, kModulo), shares[used], kModulo);

    total = (total + multiply(own, sums[most - used], kModulo)) % kModulo;
  }

  return total;
}

function main() {
  let sum = 0;

  for (const [index, share] of shares.entries()) {
    sum += index % 2 === 0 ? share : kModulo - share;
    sum %= kModulo;
    sums.push(sum);
  }

  if (length === 1 || colors === 1) {
    console.log(1);
  } else {
    const signs = new Array(length + 1).fill(0);
    let answer = 0;

    signs[1] = 1;

    for (let factor = 1; factor < length; factor++) {
      const sign = signs[factor];

      if (sign === 0) {
        continue;
      }

      for (let number = 2 * factor; number <= length; number += factor) {
        signs[number] += -sign;
      }

      answer += multiply(
        sign,
        patterns(Math.trunc((length + factor - 1) / factor)) - 1,
        kModulo,
      );
    }

    console.log(((answer % kModulo) + kModulo) % kModulo);
  }
}

main();
