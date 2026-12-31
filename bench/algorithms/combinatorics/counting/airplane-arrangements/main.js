import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [seats, people] = readPair();
const circle = seats + 1;
const all = power(2 * circle, people, kModulo);
const share = power(circle, kModulo - 2, kModulo);

console.log(multiply(multiply(all, share, kModulo), circle - people, kModulo));
