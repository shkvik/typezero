import { maxBig, minBig, readBigInts } from "../../../shared/shared.js";

const [candies = 0n, people = 1n, most = 1n, limit = 1n] = readBigInts();

function main() {
  let best = 0n;

  for (let times = 1n; times <= limit; times++) {
    if (people <= 0n || times - 1n > (candies - 1n) / people) {
      break;
    }

    const parts = people * (times - 1n) + 1n;

    if (parts <= 0n) {
      break;
    }

    const size = minBig(most, candies / parts);

    if (size > 0n && (candies / size + people - 1n) / people === times) {
      best = maxBig(best, size * times);
    }
  }

  console.log(String(best));
}

main();
