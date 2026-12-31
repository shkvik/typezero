import { Factorials, multiply, power, readPair } from "../../../shared/shared.js";

const MODULO = 1000000007;
const PRIMES = [998244353, 167772161, 469762049];

/** The product does not fit into a double: the quotient is found in doubles, the rest in the low 32 bits. */
function times(a, b, prime) {
  const quotient = Math.floor((a * b) / prime);
  const rest = (Math.imul(a, b) - Math.imul(quotient, prime)) | 0;

  if (rest < 0) {
    return rest + prime;
  }

  return rest >= prime ? rest - prime : rest;
}

/** The number theoretic transform; 3 is a primitive root of all the primes. */
function transform(values, root, prime) {
  const size = values.length;
  let reversed = 0;

  for (let index = 1; index < size; index++) {
    let bit = size >> 1;

    for (; (reversed & bit) !== 0; bit >>= 1) {
      reversed ^= bit;
    }

    reversed ^= bit;

    if (index < reversed) {
      [values[index], values[reversed]] = [values[reversed], values[index]];
    }
  }

  for (let half = 1; half < size; half *= 2) {
    const step = power(root, (prime - 1) / (half * 2), prime);

    for (let start = 0; start < size; start += half * 2) {
      let factor = 1;

      for (let index = start; index < start + half; index++) {
        const even = values[index];
        const odd = times(values[index + half], factor, prime);

        values[index] = (even + odd) % prime;
        values[index + half] = (even - odd + prime) % prime;
        factor = times(factor, step, prime);
      }
    }
  }
}

function spectrum(list, size, prime) {
  const values = new Float64Array(size);

  values.set(list.map((value) => value % prime));
  transform(values, 3, prime);

  return values;
}

function multiplied(first, second, size, prime) {
  const other = spectrum(second, size, prime);
  const result = spectrum(first, size, prime).map((value, index) => times(value, other[index], prime));
  const inverse = power(size, prime - 2, prime);

  transform(result, power(3, prime - 2, prime), prime);

  return result.map((value) => times(value, inverse, prime));
}

/** The products modulo another number are found from their rests modulo three primes. */
function convolved(first, second) {
  let size = 1;

  while (size < first.length + second.length) {
    size *= 2;
  }

  const [one, two, three] = PRIMES;
  const parts = PRIMES.map((prime) => multiplied(first, second, size, prime));
  const both = multiply(one % MODULO, two, MODULO);
  const inverseTwo = power(one % two, two - 2, two);
  const inverseThree = power(multiply(one % three, two, three), three - 2, three);

  return first.map((_, index) => {
    const a = parts[0][index];
    const b = multiply((((parts[1][index] - a) % two) + two) % two, inverseTwo, two);
    const known = (a + multiply(b, one % three, three)) % three;
    const c = multiply((parts[2][index] - known + three) % three, inverseThree, three);

    return (a + multiply(b, one, MODULO) + multiply(c, both, MODULO)) % MODULO;
  });
}

/** The sequences of both lengths, one after the other. */
function join(first, second, steps) {
  const shift = power(2, steps, MODULO);
  let factor = 1;

  const scaled = first.map((value) => {
    const own = multiply(value, factor, MODULO);

    factor = multiply(factor, shift, MODULO);

    return own;
  });

  return convolved(scaled, second);
}

function solve(length, bits) {
  if (length > bits) {
    return 0;
  }

  const factorials = new Factorials(bits, MODULO);
  const single = [0];

  for (let index = 1; index <= bits; index++) {
    single.push(power(factorials.of(index), MODULO - 2, MODULO));
  }

  let current = single;
  let steps = 1;

  for (const digit of length.toString(2).slice(1)) {
    current = join(current, current, steps);
    steps *= 2;

    if (digit === "1") {
      current = join(current, single, 1);
      steps += 1;
    }
  }

  return current.reduce(
    (total, value, index) => (total + multiply(value, factorials.arrange(bits, index), MODULO)) % MODULO,
    0,
  );
}

console.log(solve(...readPair()));
