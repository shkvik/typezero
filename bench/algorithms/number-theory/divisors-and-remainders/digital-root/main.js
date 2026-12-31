import { readBigInt } from "../../../shared/shared.js";

const most = readBigInt();
const counts = new Array(10).fill(0n);

for (let number = 1n; number <= most; number++) {
  if (
    ((number - 1n) % 9n) + 1n >= 0 &&
    ((number - 1n) % 9n) + 1n < counts.length
  ) {
    counts[((number - 1n) % 9n) + 1n] += 1n;
  }
}

function main() {
  let mistakes = 0n;

  for (let a = 1n; a <= 9n; a++) {
    for (let b = 1n; b <= 9n; b++) {
      const root = ((a * b - 1n) % 9n) + 1n;

      mistakes += (counts[a] ?? 0) * (counts[b] ?? 0) * (counts[root] ?? 0);
    }
  }

  for (let factor = 1n; factor <= most; factor++) {
    mistakes -= most / factor;
  }

  console.log(String(mistakes));
}

main();
