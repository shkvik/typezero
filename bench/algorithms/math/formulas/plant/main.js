import { powerBig, readBigInt } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const years = readBigInt();

if (years === 0n) {
  console.log(String(1n));
} else {
  const half = powerBig(2n, years - 1n, kModulo);

  console.log(String((half * ((2n * half + 1n) % kModulo)) % kModulo));
}
