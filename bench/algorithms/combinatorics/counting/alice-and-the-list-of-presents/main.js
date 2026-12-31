import { power, readPair } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [kinds, boxes] = readPair();
const ways = power(2, boxes, kModulo) - 1 + kModulo;

console.log(power(ways, kinds, kModulo));
