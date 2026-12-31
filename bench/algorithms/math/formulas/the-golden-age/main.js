import { maxBig, readBigInts } from "../../../shared/shared.js";

const [x = 2n, y = 2n, low = 1n, high = 1n] = readBigInts();
const unlucky = [low - 1n, high + 1n];

function powersOf(base) {
  const list = [1n];

  while ((list[BigInt(list.length) - 1n] ?? 0) <= high / maxBig(1n, base)) {
    list.push((list[BigInt(list.length) - 1n] ?? 0) * base);
  }

  return list;
}

for (const first of powersOf(x)) {
  for (const second of powersOf(y)) {
    const year = first + second;

    if (year >= low && year <= high) {
      unlucky.push(year);
    }
  }
}

unlucky.sort((a, b) => Number(a - b));

function main() {
  let best = 0n;

  for (let index = 1n; index < BigInt(unlucky.length); index++) {
    best = maxBig(
      best,
      (unlucky[index] ?? 0) - (unlucky[index - 1n] ?? 0) - 1n,
    );
  }

  console.log(String(best));
}

main();
