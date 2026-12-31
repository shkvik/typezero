import { powerBig, readBigPair } from "../../../shared/shared.js";

const kModulo = 1000003n;
const [exponent, people] = readBigPair();

if (exponent < 62n && people > 1n << exponent) {
  console.log("1 1");
} else {
  let twos = 0n;

  for (let rest = (people - 1n) / 2n; rest > 0n; rest /= 2n) {
    twos += rest;
  }

  const days = powerBig(2n, exponent, kModulo);
  const share = powerBig(powerBig(2n, kModulo - 2n, kModulo), twos, kModulo);
  const under = (powerBig(days, people - 1n, kModulo) * share) % kModulo;
  let different = 0n;

  if (people - 1n < kModulo) {
    different = share;

    for (let index = 1n; index < people; index++) {
      different =
        (different * ((days - index + 2n * kModulo) % kModulo)) % kModulo;
    }
  }

  console.log(`${(under - different + kModulo) % kModulo} ${under}`);
}
