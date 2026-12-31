import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [number, most] = readPair();

function main() {
  let sum = multiply(number % kModulo, most % kModulo, kModulo);
  let from = 1;

  while (from <= Math.min(number, most)) {
    const times = Math.trunc(number / Math.max(1, from));
    const to = Math.min(most, Math.trunc(number / Math.max(1, times)));
    const count = to - from + 1;
    const ends = from + to;
    const line =
      count % 2 === 0
        ? multiply(Math.trunc(count / 2) % kModulo, ends % kModulo, kModulo)
        : multiply(count % kModulo, Math.trunc(ends / 2) % kModulo, kModulo);

    sum -= multiply(line % kModulo, times % kModulo, kModulo);
    from = to + 1;
  }

  console.log(((sum % kModulo) + kModulo) % kModulo);
}

main();
