import { Factorials, readPair } from "../../../shared/shared.js";

const kModulo = 998244853;
const [ups, downs] = readPair();
const factorials = new Factorials(ups + downs, kModulo);

function main() {
  let total = 0;

  for (let level = 1; level <= ups; level++) {
    const count = level <= ups - downs ? ups : downs + level;

    total = (total + factorials.choose(ups + downs, count)) % kModulo;
  }

  console.log(total);
}

main();
