import { Factorials, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [limit, count] = readPair();
const factorials = new Factorials(limit, kModulo);

function main() {
  let answer = 0;

  for (let least = 1; least <= limit; least++) {
    answer += factorials.choose(Math.trunc(limit / least) - 1, count - 1);
  }

  console.log(answer % kModulo);
}

main();
