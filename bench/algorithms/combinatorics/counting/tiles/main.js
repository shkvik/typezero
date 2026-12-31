import { power, readPair } from "../../../shared/shared.js";

const [width, height] = readPair();

console.log(power(2, width + height, 998244353));
