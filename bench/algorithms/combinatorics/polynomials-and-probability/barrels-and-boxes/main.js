import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [food, wine, height] = readTriple();
const factorials = new Factorials(food + wine + 1, kModulo);

if (wine === 0) {
  console.log(1);
} else {
  let good = 0;

  for (let stacks = 1; stacks <= food + 1; stacks++) {
    const free = wine - stacks * height - 1;

    if (free < 0) {
      break;
    }

    const places = factorials.choose(food + 1, stacks);

    good =
      (good + multiply(places, factorials.choose(free, stacks - 1), kModulo)) %
      kModulo;
  }

  const all = factorials.choose(food + wine, wine);

  console.log(multiply(good, power(all, kModulo - 2, kModulo), kModulo));
}
