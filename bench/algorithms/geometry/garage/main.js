import { readInt } from "../../shared/shared.js";

const rank = readInt();

function main() {
  let low = 2;
  let high = 2000000000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);
    const count =
      Math.trunc((middle + 1) / 2) -
      1 +
      Math.max(0, Math.trunc(middle / 4) - 1);

    if (count >= rank) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high);
}

main();
