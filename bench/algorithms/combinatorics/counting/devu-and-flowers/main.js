import { multiply, power, readInts, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [boxes, wanted] = readPair();
const flowers = readInts();

function main() {
  let share = 1;

  for (let index = 1; index < boxes; index++) {
    share = multiply(share, power(index, kModulo - 2, kModulo), kModulo);
  }

  let ways = 0;

  for (let mask = 0; mask < 1 << boxes; mask++) {
    let left = wanted;
    let sign = 1;

    for (const [index, count] of flowers.entries()) {
      if (((mask >> index) & 1) === 1) {
        left -= count + 1;
        sign = -sign;
      }
    }

    if (left < 0) {
      continue;
    }

    let own = share;

    for (let index = 1; index < boxes; index++) {
      own = multiply(own, (left + index) % kModulo, kModulo);
    }

    ways += multiply(sign, own, kModulo);
  }

  console.log(((ways % kModulo) + kModulo) % kModulo);
}

main();
