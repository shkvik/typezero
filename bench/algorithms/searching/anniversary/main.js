import { multiply, readInts } from "../../shared/shared.js";

const [modulo = 1, low = 1, high = 1, size = 2] = readInts();

function largest() {
  let best = 1;
  const check = (divisor) => {
    if (divisor > best) {
      if (
        Math.trunc(high / divisor) - Math.trunc((low - 1) / divisor) >=
        size
      ) {
        best = divisor;
      }
    }
  };

  for (let part = 1; part * part <= high; part++) {
    check(part);
    check(Math.trunc(high / part));
  }

  return best;
}

function fibonacci(index) {
  if (index === 0 || modulo <= 0) {
    return [0, 1];
  }

  const [a, b] = fibonacci(Math.trunc(index / 2));
  const even = multiply(a, (2 * b - a + modulo) % modulo, modulo);
  const odd = (multiply(a, a, modulo) + multiply(b, b, modulo)) % modulo;

  return index % 2 === 0 ? [even, odd] : [odd, (even + odd) % modulo];
}

const [answer] = fibonacci(largest());

if (modulo > 0) {
  console.log(answer % modulo);
}
