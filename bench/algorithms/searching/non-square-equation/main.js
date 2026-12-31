import { readBigInt } from "../../shared/shared.js";

function digitSum(value) {
  let sum = 0n;

  for (let rest = value; rest > 0n; rest /= 10n) {
    sum += rest % 10n;
  }

  return sum;
}

function root(size) {
  const middle = BigInt(Math.trunc(Math.sqrt(Number(size))));

  for (let x = middle > 100n ? middle - 100n : 1n; x <= middle + 1n; x++) {
    if (x * (x + digitSum(x)) === size) {
      return x;
    }
  }

  return -1n;
}

console.log(String(root(readBigInt())));
