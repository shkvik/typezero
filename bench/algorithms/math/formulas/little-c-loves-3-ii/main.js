import { maxBig, minBig, readBigPair } from "../../../shared/shared.js";

const [first, second] = readBigPair();
const rows = minBig(first, second);
const columns = maxBig(first, second);

function chessmen() {
  if (rows === 1n) {
    return (columns / 6n) * 6n + 2n * maxBig(0n, (columns % 6n) - 3n);
  }

  if (rows === 2n) {
    const missing =
      columns === 2n ? 4n : columns === 3n || columns === 7n ? 2n : 0n;

    return 2n * columns - missing;
  }

  return rows * columns - ((rows * columns) % 2n);
}

console.log(String(chessmen()));
