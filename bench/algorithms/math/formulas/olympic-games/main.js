import { multiply, readPair, readTriple } from "../../../shared/shared.js";

const [height, width] = readPair();
const [shortest, longest, modulo] = readTriple();

function root(value) {
  if (value <= 0) {
    return 0;
  }

  let result = Math.trunc(Math.trunc(Math.sqrt(value)));

  while (result * result > value) {
    result--;
  }

  while ((result + 1) * (result + 1) <= value) {
    result++;
  }

  return result;
}

function factorsOf(size) {
  const smallest = new Array(size + 1).fill(0);

  for (let factor = 2; factor <= size; factor++) {
    if (smallest[factor] === 0) {
      for (let multiple = factor; multiple <= size; multiple += factor) {
        if (smallest[multiple] === 0) {
          smallest[multiple] = factor;
        }
      }
    }
  }

  return smallest;
}

function divisors(value, smallest) {
  let signed = [1];

  for (let rest = value; rest > 1;) {
    const factor = smallest[rest];

    if (factor < 2) {
      break;
    }

    signed = signed.concat(signed.map((divisor) => -divisor * factor));

    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
    }
  }

  return signed;
}

function pairs() {
  if (modulo <= 0) {
    return 0;
  }

  let total = 0;

  if (shortest <= 1 && longest >= 1) {
    total =
      (multiply(height + 1, width, modulo) +
        multiply(width + 1, height, modulo)) %
      modulo;
  }

  const smallest = factorsOf(height);

  for (let step = 1; step <= Math.min(height, longest); step++) {
    const most = Math.min(width, root(longest * longest - step * step));
    const least = root(shortest * shortest - step * step - 1) + 1;
    const from = shortest <= step ? 1 : least;
    let sum = 0;

    for (const signed of divisors(step, smallest)) {
      const divisor = Math.abs(signed);

      if (divisor === 0) {
        continue;
      }

      const low = Math.trunc((from + divisor - 1) / divisor);
      const high = Math.trunc(most / divisor);

      if (low > high) {
        continue;
      }

      const count = high - low + 1;
      const part =
        count * (width + 1) - Math.trunc((divisor * (low + high) * count) / 2);

      sum += signed > 0 ? part : -part;
    }

    total =
      (total + 2 * multiply(sum % modulo, height + 1 - step, modulo)) % modulo;
  }

  return total % modulo;
}

console.log(pairs());
