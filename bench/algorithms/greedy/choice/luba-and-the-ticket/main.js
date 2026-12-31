import { readText } from "../../../shared/shared.js";

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));

function cheapest(from) {
  const best = new Array(28).fill(3);

  for (let number = 0; number < 1000; number++) {
    const chosen = [
      Math.trunc(number / 100),
      Math.trunc(number / 10) % 10,
      number % 10,
    ];
    const sum = chosen.reduce((total, digit) => total + digit, 0);
    const changes = chosen.filter(
      (digit, index) => digit !== digits[from + index],
    ).length;

    best[sum] = Math.min(best[sum], changes);
  }

  return best;
}

const left = cheapest(0);
const right = cheapest(3);

console.log(Math.min(6, ...left.map((cost, sum) => cost + right[sum])));
