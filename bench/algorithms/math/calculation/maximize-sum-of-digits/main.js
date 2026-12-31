import { readBigInt } from "../../../shared/shared.js";

const number = readBigInt();
const digitSum = (value) =>
  [...String(value)].reduce(
    (sum, digit) => sum + BigInt("0123456789".indexOf(digit)),
    0n,
  );

function main() {
  let best = number;

  for (let unit = 10n; unit <= number && unit > 0n; unit *= 10n) {
    const other = (number / unit) * unit - 1n;

    if (other > 0n && digitSum(other) > digitSum(best)) {
      best = other;
    }

    if (unit >= 1000000000000000000n) {
      break;
    }
  }

  console.log(String(best));
}

main();
