import { multiply, power, readInts, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [, visits] = readPair();
const likes = readInts();
const weights = readInts();
const total = (like) =>
  weights.reduce(
    (sum, own, index) => (likes[index] === like ? sum + own : sum),
    0,
  );
const good = total(1);
const bad = total(0);

function main() {
  let chances = [1];

  for (let visit = 0; visit < visits; visit++) {
    const next = new Array(visit + 2).fill(0);

    for (const [added, chance] of chances.entries()) {
      const first = good + added;
      const second = bad - (visit - added);

      if (second < 0 || chance === 0) {
        continue;
      }

      const share = power(first + second, kModulo - 2, kModulo);
      const own = multiply(chance, share, kModulo);

      next[added + 1] =
        (next[added + 1] + multiply(own, first, kModulo)) % kModulo;
      next[added] = (next[added] + multiply(own, second, kModulo)) % kModulo;
    }

    chances = next;
  }

  let goodAfter = 0;
  let badAfter = 0;

  for (const [added, chance] of chances.entries()) {
    const second = Math.max(0, bad - (visits - added));

    goodAfter = (goodAfter + multiply(chance, good + added, kModulo)) % kModulo;
    badAfter = (badAfter + multiply(chance, second, kModulo)) % kModulo;
  }

  const goodShare = multiply(
    goodAfter,
    power(good, kModulo - 2, kModulo),
    kModulo,
  );
  const badShare = multiply(
    badAfter,
    power(bad, kModulo - 2, kModulo),
    kModulo,
  );

  for (const [index, own] of weights.entries()) {
    console.log(
      multiply(own, likes[index] === 1 ? goodShare : badShare, kModulo),
    );
  }
}

main();
