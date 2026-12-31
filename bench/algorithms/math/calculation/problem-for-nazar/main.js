import { minBig, readBigPair } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [from, to] = readBigPair();

function sumTo(count) {
  let left = count;
  let odd = 0n;
  let even = 0n;
  let stage = 1n;
  let isOdd = true;

  while (left > 0n) {
    const own = minBig(stage, left);

    if (isOdd) {
      odd += own;
    } else {
      even += own;
    }

    left -= own;
    stage *= 2n;
    isOdd = !isOdd;
  }

  const first = odd % kModulo;
  const second = even % kModulo;

  return (first * first + second * (second + 1n)) % kModulo;
}

console.log(String((sumTo(to) - sumTo(from - 1n) + kModulo) % kModulo));
