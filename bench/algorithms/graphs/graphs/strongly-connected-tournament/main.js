import { multiply, power, readInt, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const count = readInt();
const [a, b] = readPair();
const chance = multiply(a, power(b, kModulo - 2, kModulo), kModulo);
const rest = (kModulo + 1 - chance) % kModulo;
const wins = [1];
const losses = [1];

for (let index = 1; index <= count; index++) {
  wins.push(multiply(wins[index - 1], chance, kModulo));
  losses.push(multiply(losses[index - 1], rest, kModulo));
}

function main() {
  let above = new Array(count + 1).fill(0);
  const strong = [1];
  const games = [0];

  above[0] = 1;

  for (let size = 1; size <= count; size++) {
    const next = new Array(count + 1).fill(0);

    next[0] = 1;

    for (let top = 1; top <= size; top++) {
      const without = multiply(above[top], wins[top], kModulo);
      const withNew = multiply(above[top - 1], losses[size - top], kModulo);

      next[top] = (without + withNew) % kModulo;
    }

    above = next;

    let weak = 0;
    let sum = 0;

    for (let top = 1; top < size; top++) {
      const share = multiply(strong[top], above[top], kModulo);
      const played = top * (size - top) + Math.trunc((top * (top - 1)) / 2);
      const later = games[top] + games[size - top];

      weak = (weak + share) % kModulo;
      sum =
        (sum + multiply(share, (played + later) % kModulo, kModulo)) % kModulo;
    }

    const whole = (kModulo + 1 - weak) % kModulo;

    strong.push(whole);

    if (size === 1) {
      games.push(0);
      continue;
    }

    sum =
      (sum +
        multiply(
          whole,
          Math.trunc(multiply(size, size - 1, kModulo) / 2) % kModulo,
          kModulo,
        )) %
      kModulo;
    games.push(multiply(sum, power(weak, kModulo - 2, kModulo), kModulo));
  }

  console.log(games[count]);
}

main();
