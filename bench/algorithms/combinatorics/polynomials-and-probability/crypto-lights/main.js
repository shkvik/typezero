import {
  Factorials,
  multiply,
  power,
  readInt,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const factorials = new Factorials(100000, kModulo);
const tests = readInt();

for (let test = 0; test < tests; test++) {
  const [lights, gap] = readPair();
  let expected = 1;

  for (let lit = 1; lit <= lights; lit++) {
    const free = lights - (lit - 1) * (gap - 1);

    if (free < lit) {
      break;
    }

    const all = factorials.choose(lights, lit);
    const good = factorials.choose(free, lit);

    expected =
      (expected + multiply(good, power(all, kModulo - 2, kModulo), kModulo)) %
      kModulo;
  }

  console.log(expected);
}
