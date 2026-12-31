import { power, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const size = readInt();

console.log(
  (power(27, size, kModulo) - power(7, size, kModulo) + kModulo) % kModulo,
);
