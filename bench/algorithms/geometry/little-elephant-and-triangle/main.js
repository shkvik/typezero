import { multiply, readPair } from "../../shared/shared.js";

const kModulo = 1000000007;
const [width, height] = readPair();
const classes = [];

for (let kind = 0; kind < 4; kind++) {
  const xs =
    Math.trunc(kind / 2) === 0
      ? Math.trunc(width / 2) + 1
      : Math.trunc((width + 1) / 2);
  const ys =
    kind % 2 === 0 ? Math.trunc(height / 2) + 1 : Math.trunc((height + 1) / 2);

  classes.push(multiply(xs, ys, kModulo));
}

function main() {
  let total = 0;

  for (const [a, first] of classes.entries()) {
    for (const [b, second] of classes.entries()) {
      for (const [c, third] of classes.entries()) {
        const area =
          (Math.trunc(b / 2) - Math.trunc(a / 2)) * ((c % 2) - (a % 2)) -
          (Math.trunc(c / 2) - Math.trunc(a / 2)) * ((b % 2) - (a % 2));

        if (area % 2 === 0) {
          total =
            (total +
              multiply(multiply(first, second, kModulo), third, kModulo)) %
            kModulo;
        }
      }
    }
  }

  const most = Math.max(width, height);
  const totient = [];

  for (let number = 0; number <= most; number++) {
    totient.push(number);
  }

  for (let number = 1; number <= most; number++) {
    for (let multiple = 2 * number; multiple <= most; multiple += number) {
      totient[multiple] += -totient[number];
    }
  }

  const starts = (size, step) => {
    const count = Math.trunc(size / Math.max(1, step));

    return count * (size + 1) - Math.trunc((step * count * (count + 1)) / 2);
  };
  let inside = 0;

  for (let step = 1; step <= most; step++) {
    const own = totient[step] - (step === 1 ? 1 : 0);
    const wide = starts(width, step);
    const high = starts(height, step);
    const pairs =
      (2 * multiply(wide, high, kModulo) +
        multiply(wide, height + 1, kModulo) +
        multiply(high, width + 1, kModulo)) %
      kModulo;

    inside = (inside + multiply(own, pairs, kModulo)) % kModulo;
  }

  const points = multiply(width + 1, height + 1, kModulo);
  const same = (3 * multiply(points, points - 1, kModulo) + points) % kModulo;
  const flat = (same + 6 * inside) % kModulo;

  console.log((((total - flat) % kModulo) + kModulo) % kModulo);
}

main();
