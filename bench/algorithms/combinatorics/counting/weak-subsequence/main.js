import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [letters, wanted] = readPair();
const factorials = new Factorials(letters, kModulo);

function strings(length, distinct) {
  if (distinct > letters) {
    return 0;
  }

  const first = factorials.arrange(letters, distinct);
  const common = 2 * distinct - length;

  if (common <= 0) {
    const free = power(letters, -common, kModulo);

    return multiply(multiply(first, first, kModulo), free, kModulo);
  }

  const rest = factorials.arrange(letters - common, distinct - common);

  return multiply(first, rest, kModulo);
}

function main() {
  let total = 0;

  for (let run = 1; run <= letters; run++) {
    const length = wanted + run;

    total += strings(length, run) - strings(length, run + 1) + kModulo;
    total %= kModulo;
  }

  console.log(total);
}

main();
