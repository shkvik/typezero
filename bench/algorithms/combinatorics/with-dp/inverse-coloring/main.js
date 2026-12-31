import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, limit] = readPair();

function upTo(most) {
  const ways = [1];

  for (let length = 1; length <= size; length++) {
    let sum = 0;

    for (let run = 1; run <= Math.min(most, length); run++) {
      sum += ways[length - run];
    }

    ways.push(sum % kModulo);
  }

  return ways[size];
}

const counts = [0];

function main() {
  let before = 0;

  for (let most = 1; most <= size; most++) {
    const own = upTo(most);

    counts.push((own - before + kModulo) % kModulo);
    before = own;
  }

  let total = 0;

  for (let row = 1; row <= size; row++) {
    for (let column = 1; column <= size && row * column < limit; column++) {
      total =
        (total + multiply(counts[row], counts[column], kModulo)) % kModulo;
    }
  }

  console.log((2 * total) % kModulo);
}

main();
