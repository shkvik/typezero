import { maxBig, readBigInt, readText } from "../../shared/shared.js";

const kMost = 1000000000000000000n;

function smallest(base, text) {
  const best = [0n];

  for (let end = 1n; end <= BigInt(text.length); end++) {
    let found = undefined;

    for (let start = maxBig(0n, end - 10n); start < end; start++) {
      const piece = text.slice(Number(start), Number(end));
      const digit = BigInt(piece);
      const before = best[start];

      if (before === undefined || digit >= base || base <= 0n) {
        continue;
      }
      if (BigInt(piece.length) > 1n && piece.startsWith("0")) {
        continue;
      }
      if (before > (kMost - digit) / base) {
        continue;
      }

      const value = before * base + digit;

      if (found === undefined || value < found) {
        found = value;
      }
    }

    best.push(found);
  }

  return best[BigInt(text.length)] ?? -1n;
}

const base = readBigInt();

console.log(String(smallest(base, readText())));
