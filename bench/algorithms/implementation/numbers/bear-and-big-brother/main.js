import { readPair } from "../../../shared/shared.js";

function main() {
  let [limak, bob] = readPair();
  let years = 0;

  while (limak <= bob) {
    limak *= 3;
    bob *= 2;
    years++;
  }

  console.log(years);
}

main();
