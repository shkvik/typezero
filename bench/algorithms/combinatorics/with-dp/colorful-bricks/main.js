import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [bricks, colors, changes] = readTriple();
const factorials = new Factorials(bricks, kModulo);
const places = factorials.choose(bricks - 1, changes);
const others = power(colors - 1, changes, kModulo);

console.log(multiply(multiply(places, colors, kModulo), others, kModulo));
