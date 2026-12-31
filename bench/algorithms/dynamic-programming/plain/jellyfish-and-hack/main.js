import { multiply, readPair } from "../../../shared/shared.js";

const MODULO = 1000000007;
const [size, limit] = readPair();
/** The permutations by the number of steps are a polynomial; it is found from its values in many points. */
const degree = (size * (size + 1)) / 2;
const inverses = [0, 1];

for (let index = 2; index <= degree + 1; index++) {
  inverses.push(multiply(MODULO - Math.floor(MODULO / index), inverses[MODULO % index], MODULO));
}

/** The rest of a number that fits into a double: faster than the operator in a hot loop. */
function rest(value) {
  const result = value - Math.floor(value / MODULO) * MODULO;

  if (result < 0) {
    return result + MODULO;
  }

  return result >= MODULO ? result - MODULO : result;
}

/** The product of x - point for all the points. */
function productOfPoints() {
  const product = new Float64Array(degree + 2);

  product[0] = 1;

  for (let point = 0; point <= degree; point++) {
    for (let place = point + 1; place > 0; place--) {
      product[place] = rest(product[place - 1] - point * product[place]);
    }

    product[0] = rest(-point * product[0]);
  }

  return product;
}

function valueAt(point) {
  // Each value is kept in two parts, so the sums of the products fit into doubles.
  const values = new Float64Array(size + 1);
  const highs = new Float64Array(size + 1);
  const lows = new Float64Array(size + 1);
  let powered = 1;
  let factorial = 1;

  for (let length = 0; length <= size; length++) {
    let high = 0;
    let low = 0;

    for (let left = 0; left < length; left++) {
      high += highs[left] * values[length - 1 - left];
      low += lows[left] * values[length - 1 - left];
    }

    if (length === 0) {
      values[0] = 1;
    } else {
      powered = multiply(powered, point, MODULO);
      factorial = multiply(factorial, length, MODULO);

      const sum = ((high % MODULO) * 32768 + (low % MODULO)) % MODULO;

      values[length] = multiply(multiply(sum, powered, MODULO), inverses[length], MODULO);
    }

    highs[length] = Math.floor(values[length] / 32768);
    lows[length] = values[length] % 32768;
  }

  return multiply(values[size], factorial, MODULO);
}

function atLeast() {
  if (limit > degree) {
    return 0;
  }

  const product = productOfPoints();
  let scale = degree % 2 === 0 ? 1 : MODULO - 1;
  let total = 0;

  for (let index = 1; index <= degree; index++) {
    scale = multiply(scale, inverses[index], MODULO);
  }

  for (let point = 0; point <= degree; point++) {
    let coefficient = 0;
    let sum = 0;

    for (let place = degree + 1; place > limit; place--) {
      coefficient = rest(product[place] + point * coefficient);
      sum += coefficient;
    }

    total = (total + multiply(multiply(sum % MODULO, scale, MODULO), valueAt(point), MODULO)) % MODULO;
    scale = multiply(multiply(scale, degree - point, MODULO), inverses[point + 1], MODULO);
    scale = (MODULO - scale) % MODULO;
  }

  return total;
}

console.log(atLeast());
