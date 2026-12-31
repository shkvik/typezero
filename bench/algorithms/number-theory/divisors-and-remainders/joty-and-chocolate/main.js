import { maxBig, minBig, readBigInts } from "../../../shared/shared.js";

const input = readBigInts();
const count = input[0n] ?? 0;
const red = maxBig(1n, input[1n] ?? 0);
const blue = maxBig(1n, input[2n] ?? 0);

function divisor(a, b) {
  return b === 0n ? a : divisor(b, a % b);
}

const both = (red / maxBig(1n, divisor(red, blue))) * blue;
const redPrice = input[3n] ?? 0;
const bluePrice = input[4n] ?? 0;
const lost = (count / maxBig(1n, both)) * minBig(redPrice, bluePrice);

console.log(
  String((count / red) * redPrice + (count / blue) * bluePrice - lost),
);
