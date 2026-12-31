import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [spots, trees, height] = readTriple();
const factorials = new Factorials(spots + trees, kModulo);
const free = spots - (height + 1) * trees;

function main() {
  let alleys = 0;

  for (let count = 0; count <= trees && count * height <= free; count++) {
    const chosen = multiply(
      factorials.choose(trees, count),
      power(2, trees - count, kModulo),
      kModulo,
    );
    const places = factorials.choose(free - count * height + trees, trees);
    const part = multiply(chosen, places, kModulo);

    alleys += count % 2 === 0 ? part : kModulo - part;
  }

  console.log(alleys % kModulo);
}

main();
