import { Table, multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, most] = readPair();
const moved = new Table(2 * most + 1, most + 1, 0);
const choices = [1];

moved.set(0, 0, 1);

for (let count = 1; count <= 2 * most; count++) {
  const inverse = power(count, kModulo - 2, kModulo);
  const next = multiply(
    choices[count - 1],
    Math.max(0, size - count + 1),
    kModulo,
  );

  choices.push(multiply(next, inverse, kModulo));

  for (let swaps = 1; swaps <= most; swaps++) {
    const joined = moved.get(count - 1, swaps - 1);
    const paired = count >= 2 ? moved.get(count - 2, swaps - 1) : 0;

    moved.set(
      count,
      swaps,
      multiply(count - 1, (joined + paired) % kModulo, kModulo),
    );
  }
}

const exact = [];

for (let swaps = 0; swaps <= most; swaps++) {
  let total = 0;

  for (const [count, ways] of choices.entries()) {
    total =
      (total + multiply(ways, moved.get(count, swaps), kModulo)) % kModulo;
  }

  const earlier = swaps >= 2 ? exact[swaps - 2] : 0;

  exact.push((total + earlier) % kModulo);
}

console.log(exact.slice(1).join(" "));
