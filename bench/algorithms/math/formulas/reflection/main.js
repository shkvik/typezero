import { maxBig, readBigPair } from "../../../shared/shared.js";

const [low, high] = readBigPair();

function weight(number) {
  let unit = 1n;

  while (unit <= number) {
    unit *= 10n;
  }

  return number * (unit - 1n - number);
}

function main() {
  let best = maxBig(weight(low), weight(high));

  for (let unit = 10n; unit <= 10000000000n; unit *= 10n) {
    const middle = unit / 2n;

    if (middle >= low && middle <= high) {
      best = maxBig(best, weight(middle));
    }
  }

  console.log(String(best));
}

main();
