import { multiply, power, readTriple } from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, base, limit] = readTriple();
const whole = power(base, size, kModulo);
const answers = [1];

function main() {
  let ways = 1;
  let share = 1;

  for (let rank = 1; rank <= limit; rank++) {
    const free = whole - share + kModulo;
    const next = multiply(share, base, kModulo);
    const bases = multiply(share, next - 1 + kModulo, kModulo);

    if (free % kModulo === 0 || ways === 0) {
      ways = 0;
    } else {
      const square = multiply(free % kModulo, free % kModulo, kModulo);

      ways = multiply(ways, square, kModulo);
      ways = multiply(ways, power(bases, kModulo - 2, kModulo), kModulo);
    }

    answers.push(ways);
    share = next;
  }

  console.log(answers.join(" "));
}

main();
