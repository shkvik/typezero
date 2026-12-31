import {
  Factorials,
  multiply,
  power,
  readInts,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [, longest] = readPair();
const bars = readInts();
const total = bars.reduce((sum, bar) => sum + bar, 0);
const pieces = longest > 0 ? Math.trunc(total / longest) + 1 : 1;
const factorials = new Factorials(pieces + 1, kModulo);
const width = bars.length + 1;
const inverseTotal = power(total, kModulo - 2, kModulo);

function termsOf(bar) {
  const terms = [];

  for (let cuts = 0; cuts === 0 || bar - cuts * longest > 0; cuts++) {
    const weight = multiply(
      bar - multiply(cuts, longest, kModulo),
      inverseTotal,
      kModulo,
    );
    const sign = cuts % 2 === 0 ? 1 : kModulo - 1;
    const near = multiply(
      sign,
      power(weight, Math.max(0, cuts - 1), kModulo),
      kModulo,
    );
    const inverse = factorials.arrange(cuts, cuts);
    const least = factorials.arrange(cuts - 1, cuts - 1);

    if (cuts === 0) {
      terms.push({ own: 1, less: 0 });
      continue;
    }

    terms.push({
      own: multiply(
        multiply(near, weight, kModulo),
        power(inverse, kModulo - 2, kModulo),
        kModulo,
      ),
      less: multiply(near, power(least, kModulo - 2, kModulo), kModulo),
    });
  }

  return terms;
}

function main() {
  let sums = new Array((pieces + 1) * width).fill(0);
  let reach = 0;

  sums[0] = 1;

  for (const bar of bars) {
    const next = new Array((pieces + 1) * width).fill(0);
    const terms = termsOf(bar);

    for (let cuts = 0; cuts <= reach; cuts++) {
      for (let lower = 0; lower < width; lower++) {
        const value = sums[multiply(cuts, width, kModulo) + lower] % kModulo;

        if (value === 0) {
          continue;
        }

        for (const [more, term] of terms.entries()) {
          const cell = (cuts + more) * width + lower;

          next[cell] =
            (next[cell] + multiply(value, term.own, kModulo)) % kModulo;

          if (lower + 1 < width) {
            next[cell + 1] =
              (next[cell + 1] + multiply(value, term.less, kModulo)) % kModulo;
          }
        }
      }
    }

    reach += terms.length - 1;
    sums = next;
  }

  let expected = 0;

  for (let cuts = 1; cuts <= reach; cuts++) {
    const share = multiply(
      multiply(cuts, longest, kModulo),
      inverseTotal,
      kModulo,
    );
    const inverse = power(share, kModulo - 2, kModulo);

    for (let lower = 0; lower < width && lower <= cuts; lower++) {
      const degree = cuts - lower;
      const value = sums[multiply(cuts, width, kModulo) + lower] % kModulo;
      const scale = multiply(
        factorials.of(degree),
        power(inverse, degree + 1, kModulo),
        kModulo,
      );

      expected = (expected + multiply(value, scale, kModulo)) % kModulo;
    }
  }

  console.log((kModulo - expected) % kModulo);
}

main();
