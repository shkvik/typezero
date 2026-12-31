import { minBig, readBigPair } from "../../../shared/shared.js";

const [number, base] = readBigPair();

function zerosBy(prime, times) {
  if (prime <= 1n || times <= 0n) {
    return 0n;
  }

  let total = 0n;

  for (let left = number / prime; left > 0n; left /= prime) {
    total += left;
  }

  return total / times;
}

function main() {
  let rest = base;
  let answer = -1n;

  for (let prime = 2n; prime * prime <= rest; prime++) {
    let times = 0n;

    while (rest % prime === 0n) {
      rest /= prime;
      times++;
    }

    if (times > 0n) {
      const own = zerosBy(prime, times);

      answer = answer < 0n ? own : minBig(answer, own);
    }
  }

  if (rest > 1n) {
    const own = zerosBy(rest, 1n);

    answer = answer < 0n ? own : minBig(answer, own);
  }

  console.log(String(answer));
}

main();
