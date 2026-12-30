function countArrays(length, wanted, bits, modulo) {
  const multiply = (first, second) => [
    (first[0] * second[0] + first[1] * second[2]) % modulo,
    (first[0] * second[1] + first[1] * second[3]) % modulo,
    (first[2] * second[0] + first[3] * second[2]) % modulo,
    (first[2] * second[1] + first[3] * second[3]) % modulo,
  ];

  const power = (base) => {
    let result = [1n, 0n, 0n, 1n];
    let square = base;

    for (let left = length; left > 0n; left /= 2n) {
      if (left % 2n === 1n) {
        result = multiply(result, square);
      }

      square = multiply(square, square);
    }

    return result;
  };

  const pairs = power([1n, 1n, 1n, 0n]);
  const doubled = power([2n, 0n, 0n, 1n]);
  const zeros = (pairs[0] + pairs[1]) % modulo;
  const ones = (doubled[0] - zeros + modulo) % modulo;
  let left = wanted;
  let result = 1n % modulo;

  for (let bit = 0; bit < bits; bit++) {
    result = (result * (left % 2n === 1n ? ones : zeros)) % modulo;
    left /= 2n;
  }

  return left > 0n ? 0 : Number(result);
}
