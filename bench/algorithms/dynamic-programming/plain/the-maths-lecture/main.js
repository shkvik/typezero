import { multiply, power, readTriple } from "../../../shared/shared.js";

const [length, given, base] = readTriple();
const divisor = Math.max(1, given);
const modulo = Math.max(1, base);

function main() {
  let states = new Array(divisor).fill(0);
  let shift = 1 % divisor;
  let answer = 0;

  states[0] = 1;

  for (let place = 1; place <= length; place++) {
    const next = new Array(divisor).fill(0);
    const rest = length - place;
    const free = rest === 0 ? 1 : 9 * power(10, rest - 1, modulo);

    for (let digit = 0; digit < 10; digit++) {
      for (const [before, ways] of states.entries()) {
        const after = (before + digit * shift) % divisor;
        const empty = before === 0 && digit === 0;

        if (after !== 0 || empty) {
          next[after] = (next[after] + ways) % modulo;
        } else if (rest > 0 || digit > 0) {
          answer = (answer + multiply(ways, free % modulo, modulo)) % modulo;
        }
      }
    }

    states = next;
    shift = (shift * 10) % divisor;
  }

  console.log(answer % modulo);
}

main();
