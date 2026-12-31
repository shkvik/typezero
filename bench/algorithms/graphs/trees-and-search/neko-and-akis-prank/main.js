import { readInt } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const pairs = readInt();

function main() {
  let ways = [1];
  let answer = 0;

  for (let length = 1; length <= 2 * pairs; length++) {
    const next = new Array(pairs + 2).fill(0);
    const rest = 2 * pairs - length;

    for (let balance = 0; balance <= Math.min(rest, pairs); balance++) {
      const count = (ways[balance - 1] ?? 0) + (ways[balance + 1] ?? 0);

      if (balance >= 0 && balance < next.length) {
        next[balance] = count % kModulo;
      }

      if (length % 2 === 1) {
        answer = (answer + count) % kModulo;
      }
    }

    ways = next;
  }

  console.log(answer);
}

main();
