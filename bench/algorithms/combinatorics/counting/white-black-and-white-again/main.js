import { Factorials, multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000009;
const [days, good, bad] = readTriple();
const factorials = new Factorials(5000, kModulo);

function main() {
  let ways = 0;

  for (let black = 1; black <= days - 2; black++) {
    const white = days - black;
    const first = multiply(
      factorials.choose(good - 1, white - 1),
      white - 1,
      kModulo,
    );
    const second = factorials.choose(bad - 1, black - 1);

    ways = (ways + multiply(first % kModulo, second, kModulo)) % kModulo;
  }

  const orders = multiply(factorials.of(good), factorials.of(bad), kModulo);

  console.log(multiply(ways, orders, kModulo));
}

main();
