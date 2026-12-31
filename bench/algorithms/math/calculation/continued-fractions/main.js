import {
  readBigInt,
  readBigInts,
  readBigPair,
} from "../../../shared/shared.js";

const [over, under] = readBigPair();

readBigInt();

const parts = readBigInts();

if (
  BigInt(parts.length) > 1n &&
  (parts[BigInt(parts.length) - 1n] ?? 0) === 1n
) {
  parts.pop();
  if (
    BigInt(parts.length) - 1n >= 0 &&
    BigInt(parts.length) - 1n < parts.length
  ) {
    parts[BigInt(parts.length) - 1n] += 1n;
  }
}

const own = [];

function main() {
  let first = over;
  let second = under;

  while (second > 0n) {
    const rest = first % second;

    own.push(first / second);
    first = second;
    second = rest;
  }

  console.log(own.join(" ") === parts.join(" ") ? "YES" : "NO");
}

main();
