import { Factorials, readPair } from "../../../shared/shared.js";

const kModulo = 1000003;
const [bricks, width] = readPair();
const factorials = new Factorials(bricks + width, kModulo);
const walls = factorials.choose(bricks + width, width);

console.log((walls + kModulo - 1) % kModulo);
