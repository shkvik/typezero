import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [length, range] = readPair();
const factorials = new Factorials(length, kModulo);
const sums = [0, 1];

function main() {
  let songs = 1;

  for (let signs = 1; signs < length; signs++) {
    const from = Math.max(0, signs - range + 1);
    const parts = (sums[signs] - sums[from] + kModulo) % kModulo;

    sums.push((sums[signs] + parts) % kModulo);
    songs += 2 * multiply(factorials.choose(length - 1, signs), parts, kModulo);
  }

  console.log(songs % kModulo);
}

main();
