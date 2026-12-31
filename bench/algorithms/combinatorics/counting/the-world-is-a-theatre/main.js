import { readBigTriple } from "../../../shared/shared.js";

const [boys, girls, actors] = readBigTriple();

function choose(all, taken) {
  if (taken < 0n || taken > all) {
    return 0n;
  }

  let ways = 1n;

  for (let index = 1n; index <= taken; index++) {
    ways = (ways * (all - taken + index)) / index;
  }

  return ways;
}

function main() {
  let total = 0n;

  for (let count = 4n; count < actors; count++) {
    total += choose(boys, count) * choose(girls, actors - count);
  }

  console.log(String(total));
}

main();
