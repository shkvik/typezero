import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [last, degree] = readPair();
const size = degree + 2;
const smallest = new Array(size + 1).fill(0);
const powers = [degree === 0 ? 1 : 0, 1];
const sums = [0];

for (let number = 2; number <= size; number++) {
  if (smallest[number] === 0) {
    powers.push(power(number, degree, kModulo));

    for (let multiple = number; multiple <= size; multiple += number) {
      if (smallest[multiple] === 0) {
        smallest[multiple] = number;
      }
    }
  } else {
    const factor = Math.max(1, smallest[number]);

    powers.push(
      multiply(powers[factor], powers[Math.trunc(number / factor)], kModulo),
    );
  }
}

for (let number = 1; number <= size; number++) {
  sums.push((sums[number - 1] + powers[number]) % kModulo);
}

if (last <= size) {
  console.log(sums[last]);
} else {
  const factorials = new Factorials(size, kModulo);
  let product = 1;

  for (let number = 0; number <= size; number++) {
    product = multiply(product, last - number, kModulo);
  }

  let answer = 0;
  const inverses = [0, 1];

  for (let index = 1; index <= size; index++) {
    const under = multiply(
      factorials.of(index),
      factorials.of(size - index),
      kModulo,
    );
    const near = multiply(under, last - index, kModulo);
    const share = multiply(
      sums[index],
      power(near, kModulo - 2, kModulo),
      kModulo,
    );

    answer += (size - index) % 2 === 0 ? share : kModulo - share;
  }

  console.log(multiply(answer % kModulo, product, kModulo));
}
