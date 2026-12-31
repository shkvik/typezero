import { Factorials, power, readBigTriple } from "../../../shared/shared.js";

const MODULO = 1000000007n;

/** The number a + b * sqrt(5). */
class Surd {
  constructor(a, b) {
    this.a = a;
    this.b = b;
  }

  times(other) {
    const a = this.a * other.a + this.b * other.b * 5n;
    const b = this.a * other.b + this.b * other.a;
    return new Surd(a % MODULO, b % MODULO);
  }

  minus(other) {
    return new Surd((this.a - other.a + MODULO) % MODULO, (this.b - other.b + MODULO) % MODULO);
  }

  scaled(factor) {
    return new Surd((this.a * factor) % MODULO, (this.b * factor) % MODULO);
  }

  powered(exponent) {
    let result = new Surd(1n, 0n);
    let square = this;
    for (let left = exponent; left > 0n; left /= 2n) {
      if (left % 2n === 1n) {
        result = result.times(square);
      }
      square = square.times(square);
    }
    return result;
  }

  inverse() {
    const norm = (this.a * this.a - this.b * this.b * 5n) % MODULO;
    return new Surd(this.a, (MODULO - this.b) % MODULO).scaled(inverseOf((norm + MODULO) % MODULO));
  }
}

function inverseOf(value) {
  return BigInt(power(Number(value), Number(MODULO) - 2, Number(MODULO)));
}

function seriesSum(ratio, from, to) {
  if (ratio.a === 1n && ratio.b === 0n) {
    return new Surd((to - from + 1n) % MODULO, 0n);
  }
  const top = ratio.powered(to + 1n).minus(ratio.powered(from));
  return top.times(ratio.minus(new Surd(1n, 0n)).inverse());
}

/** The coefficients of x * (x - 1) * ... with so many factors. */
function fallingFactorial(count) {
  let terms = [1n];
  for (let step = 0n; step < count; step++) {
    const next = new Array(terms.length + 1).fill(0n);
    for (const [index, term] of terms.entries()) {
      next[index + 1] = (next[index + 1] + term) % MODULO;
      next[index] = (next[index] + term * (MODULO - step)) % MODULO;
    }
    terms = next;
  }
  return terms;
}

const [count, from, to] = readBigTriple();
const factorials = new Factorials(Number(count), Number(MODULO));
const half = (MODULO + 1n) / 2n;
const phi = new Surd(half, half);
const psi = new Surd(half, MODULO - half);
const root = new Surd(0n, 1n).inverse();
let total = 0n;
for (const [index, factor] of fallingFactorial(count).entries()) {
  const degree = BigInt(index);
  let sum = new Surd(0n, 0n);
  for (let first = 0n; first <= degree; first++) {
    const ratio = phi.powered(first).times(psi.powered(degree - first));
    const choices = BigInt(factorials.choose(index, Number(first)));
    const minus = (degree - first) % 2n === 0n ? MODULO - choices : choices;
    sum = sum.minus(seriesSum(ratio, from + 2n, to + 2n).scaled(minus));
  }
  total = (total + factor * sum.times(root.powered(degree)).a) % MODULO;
}
console.log(String((total * inverseOf(BigInt(factorials.of(Number(count))))) % MODULO));
