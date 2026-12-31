import { readPair } from "../../../shared/shared.js";

const [socks, step] = readPair();

function main() {
  let left = socks;
  let days = 0;

  while (left > 0) {
    days++;
    left--;

    if (step > 0 && days % step === 0) {
      left++;
    }
  }

  console.log(days);
}

main();
