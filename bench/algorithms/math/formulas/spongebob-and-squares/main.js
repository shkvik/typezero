import { readBigInt } from "../../../shared/shared.js";

const squares = readBigInt();
const pairs = [];
const mirrored = [];

for (let rows = 1n; ; rows++) {
  const own = (rows * (rows + 1n) * (2n * rows + 1n)) / 6n;

  if (own > squares) {
    break;
  }

  const step = (rows * (rows + 1n)) / 2n;

  if (step > 0n && (squares - own) % step === 0n) {
    const columns = rows + (squares - own) / step;

    pairs.push(`${rows} ${columns}`);

    if (rows !== columns) {
      mirrored.push(`${columns} ${rows}`);
    }
  }
}

mirrored.reverse();
console.log(String(BigInt(pairs.length) + BigInt(mirrored.length)));

for (const pair of [...pairs, ...mirrored]) {
  console.log(String(pair));
}
