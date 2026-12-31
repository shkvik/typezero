import { readBigPair } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [limit, divisor] = readBigPair();
const rests = ((divisor * (divisor - 1n)) / 2n) % kModulo;
const factors = ((limit * (limit + 1n)) / 2n) % kModulo;

console.log(
  String((rests * ((factors * divisor + limit) % kModulo)) % kModulo),
);
