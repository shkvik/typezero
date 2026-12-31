import { powerBig, readBigTriple } from "../../../shared/shared.js";

const kModulo = 998244353n;
const [size, base, limit] = readBigTriple();
const whole = powerBig(base, size, kModulo);
const answers = [1n];

function main() {
  let ways = 1n;
  let share = 1n;

  for (let rank = 1n; rank <= limit; rank++) {
    const free = whole - share + kModulo;
    const next = (share * base) % kModulo;
    const bases = (share * (next - 1n + kModulo)) % kModulo;

    if (free % kModulo === 0n || ways === 0n) {
      ways = 0n;
    } else {
      const square = ((free % kModulo) * (free % kModulo)) % kModulo;

      ways = (ways * square) % kModulo;
      ways = (ways * powerBig(bases, kModulo - 2n, kModulo)) % kModulo;
    }

    answers.push(ways);
    share = next;
  }

  console.log(answers.join(" "));
}

main();
