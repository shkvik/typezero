import { multiply, readInts, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [size] = readPair();
const digits = readInts().sort((a, b) => a - b);
const half = Math.trunc(size / 2);
const least = digits[0];
const steps = digits.slice(1).map((digit) => digit - least);
const most = half * (digits[digits.length - 1] - least);
const inverses = [0, 1];
const counts = [1];

function main() {
  let total = 1;

  for (let sum = 1; sum <= most; sum++) {
    if (sum > 1) {
      const own = multiply(
        kModulo - Math.trunc(kModulo / sum),
        inverses[kModulo % sum],
        kModulo,
      );

      inverses.push(own % kModulo);
    }

    let value = 0;

    for (const step of steps) {
      if (step <= sum) {
        const factor = half * step - (sum - step);

        value =
          (value + multiply(factor, counts[sum - step], kModulo)) % kModulo;
      }
    }

    value = multiply((value + kModulo) % kModulo, inverses[sum], kModulo);
    counts.push(value);
    total = (total + multiply(value, value, kModulo)) % kModulo;
  }

  console.log(total);
}

main();
