import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 998244353;
const digits = readInt();
const powers = [1];
const blocks = [];

for (let index = 1; index <= digits; index++) {
  powers.push((powers[index - 1] * 10) % kModulo);
}

for (let length = 1; length < digits; length++) {
  const free = digits - length;
  const sides = 180 * powers[free - 1];
  const inner = multiply(
    (free - 1) * 810,
    powers[Math.max(0, free - 2)],
    kModulo,
  );

  blocks.push(((sides % kModulo) + (inner % kModulo)) % kModulo);
}

blocks.push(10);
console.log(blocks.join(" "));
