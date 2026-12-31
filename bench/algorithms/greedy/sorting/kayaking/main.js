import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const weights = readInts().sort((a, b) => a - b);

function main() {
  let best = 1000000;

  for (let first = 0; first < weights.length; first++) {
    for (let second = first + 1; second < weights.length; second++) {
      const paired = weights.filter(
        (_, index) => index !== first && index !== second,
      );
      let sum = 0;

      for (let index = 0; index + 1 < paired.length; index += 2) {
        sum += paired[index + 1] - paired[index];
      }

      best = Math.min(best, sum);
    }
  }

  console.log(best);
}

main();
