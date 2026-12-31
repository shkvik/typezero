import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [houses, near] = readPair();
const inside = power(near, near - 1, kModulo);
const outside = power(houses - near, houses - near, kModulo);

console.log(multiply(inside, outside, kModulo));
