import { readInts } from "../../../shared/shared.js";

const [twos = 0, threes = 0, fives = 0, sixes = 0] = readInts();
const big = Math.min(twos, fives, sixes);
const small = Math.min(threes, twos - big);

console.log(big * 256 + small * 32);
