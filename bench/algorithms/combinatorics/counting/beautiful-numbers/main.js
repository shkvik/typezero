import { Factorials, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [a, b, length] = readTriple();
const factorials = new Factorials(length, kModulo);

function isGood(value) {
  for (let rest = value; rest > 0; rest = Math.trunc(rest / 10)) {
    if (rest % 10 !== a && rest % 10 !== b) {
      return false;
    }
  }

  return true;
}

function main() {
  let total = 0;

  for (let count = 0; count <= length; count++) {
    if (isGood(count * a + (length - count) * b)) {
      total = (total + factorials.choose(length, count)) % kModulo;
    }
  }

  console.log(total);
}

main();
