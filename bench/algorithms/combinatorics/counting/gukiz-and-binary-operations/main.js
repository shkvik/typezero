function countArrays(length, wanted, bits, modulo) {
  const multiply = (first, second) => {
    return {
      a: (first.a * second.a + first.b * second.c) % modulo,
      b: (first.a * second.b + first.b * second.d) % modulo,
      c: (first.c * second.a + first.d * second.c) % modulo,
      d: (first.c * second.b + first.d * second.d) % modulo,
    };
  };

  const power = (base) => {
    let result = { a: 1n, b: 0n, c: 0n, d: 1n };
    let square = base;

    for (let left = length; left > 0n; left /= 2n) {
      if (left % 2n === 1n) {
        result = multiply(result, square);
      }

      square = multiply(square, square);
    }

    return result;
  };

  const pairs = power({ a: 1n, b: 1n, c: 1n, d: 0n });
  const doubled = power({ a: 2n, b: 0n, c: 0n, d: 1n });
  const zeros = (pairs.a + pairs.b) % modulo;
  const ones = (doubled.a - zeros + modulo) % modulo;
  let left = wanted;
  let result = 1n % modulo;

  for (let bit = 0; bit < bits; bit++) {
    result = (result * (left % 2n === 1n ? ones : zeros)) % modulo;
    left /= 2n;
  }

  return left > 0n ? 0 : Number(result);
}
