import { readBigInt } from "../../../shared/shared.js";

const slices = readBigInt() + 1n;

if (slices === 1n) {
  console.log(String(0n));
} else {
  console.log(String(slices % 2n === 0n ? slices / 2n : slices));
}
