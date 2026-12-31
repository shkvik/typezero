import { multiply, power, readTriple } from "../../../shared/shared.js";

const kModulo = 1_000_003;
const [width, widest, highest] = readTriple();
function product(one, other, shift) {
  const result = new Array(Math.trunc((one.length + other.length) / 2)).fill(0);

  for (const [first, own] of one.entries()) {
    for (const [second, value] of other.entries()) {
      if ((first + second) % 2 === shift) {
        const place = Math.trunc((first + second) / 2);

        result[place] =
          (result[place] + multiply(own, value, kModulo)) % kModulo;
      }
    }
  }

  return result;
}

function main() {
  let upper = [1];
  let lower = [1];
  let ways = 1;

  for (let index = 0; index <= widest; index++) {
    lower.push(kModulo - ways);
    ways = multiply(ways, highest, kModulo);
  }

  for (let left = width + 1; left > 0; left = Math.trunc(left / 2)) {
    const mirror = lower.map((value, index) =>
      index % 2 === 0 ? value : kModulo - value,
    );

    upper = product(upper, mirror, left % 2);
    lower = product(lower, mirror, 0);
  }

  const share = power(lower[0], kModulo - 2, kModulo);

  console.log(multiply(upper[0], share, kModulo));
}

main();
