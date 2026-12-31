import { readPair } from "../../../shared/shared.js";

function main() {
  let [low, high] = readPair();
  let minutes = 0;

  while (low > 0 && high > 0 && (low > 1 || high > 1)) {
    if (low > high) {
      const own = low;

      low = high;
      high = own;
    }

    low++;
    high -= 2;
    minutes++;
  }

  console.log(minutes);
}

main();
