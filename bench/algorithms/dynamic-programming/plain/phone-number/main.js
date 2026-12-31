import { readText } from "../../../shared/shared.js";

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));

function main() {
  let ways = new Array(10).fill(1);

  for (const digit of digits.slice(1)) {
    const next = new Array(10).fill(0);

    for (const [last, count] of ways.entries()) {
      const sum = digit + last;

      next[Math.trunc(sum / 2)] += count;

      if (sum % 2 === 1) {
        next[Math.trunc(sum / 2) + 1] += count;
      }
    }

    ways = next;
  }

  const all = ways.reduce((sum, count) => sum + count, 0);
  const isOwn = digits.every(
    (digit, index) => index === 0 || Math.abs(digit - digits[index - 1]) <= 1,
  );

  console.log(isOwn ? all - 1 : all);
}

main();
