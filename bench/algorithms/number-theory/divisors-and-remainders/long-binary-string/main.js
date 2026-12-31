import { multiply, readText } from "../../../shared/shared.js";

const text = readText();

class Field {
  constructor(polynomial) {
    this.polynomial = polynomial;

    let degree = 0n;

    while (polynomial >> (degree + 1n) !== 0n) {
      degree++;
    }

    this.degree = degree;
  }

  multiply(first, second) {
    let result = 0n;

    for (let bit = this.degree; bit >= 0n; bit--) {
      result = this.shifted(result);

      if (((second >> bit) & 1n) === 1n) {
        result ^= first;
      }
    }

    return result;
  }

  shifted(value) {
    const next = value << 1n;

    return ((next >> this.degree) & 1n) === 1n ? next ^ this.polynomial : next;
  }
}

function orderOf(polynomial) {
  if (polynomial === 1n) {
    return 1n;
  }

  const kSteps = 1n << 18n;
  const field = new Field(polynomial);
  const small = new Map();
  let value = 1n;

  for (let step = 0n; step < kSteps; step++) {
    small.set(value, step);
    value = field.shifted(value);
  }

  const giant = value;

  for (let step = 1n; ; step++) {
    const back = small.get(value);

    if (back !== undefined) {
      return step * kSteps - back;
    }

    value = field.multiply(value, giant);
  }
}

const first = BigInt(text.indexOf("1"));

if (first === -1n) {
  console.log(String(-1n));
} else {
  const digits = text.slice(
    Number(first),
    Number(BigInt(text.lastIndexOf("1")) + 1n),
  );
  const polynomial = [...digits].reduce(
    (sum, digit) => sum * 2n + (digit === "1" ? 1n : 0n),
    0n,
  );

  console.log(String(first + 1n), String(first + 1n + orderOf(polynomial)));
}
