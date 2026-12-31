import { multiply, power, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;

function expectedLength(most) {
  const mobius = new Array(most + 1).fill(0);
  let result = 1;

  mobius[1] += 1;

  for (let divisor = 1; divisor <= most; divisor++) {
    const sign = mobius[divisor];

    for (let place = 2 * divisor; place <= most; place += divisor) {
      mobius[place] += -sign;
    }

    if (divisor > 1 && sign !== 0) {
      const count = Math.trunc(most / divisor);
      const share = multiply(
        count,
        power(most - count, kModulo - 2, kModulo),
        kModulo,
      );

      result += kModulo - multiply(sign, share % kModulo, kModulo);
    }
  }

  return result % kModulo;
}

console.log(expectedLength(readInt()));
