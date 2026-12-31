import { Table, multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [count, places, favourite] = readTriple();

function ways() {
  if (count > places) {
    return 0;
  }

  let states = new Table(count + 2, count + 2, 0);

  states.set(0, 0, 1);

  for (let place = 1; place <= places; place++) {
    const next = new Table(count + 2, count + 2, 0);

    for (let opened = 0; opened <= Math.min(count, place); opened++) {
      for (let closed = 0; closed <= opened; closed++) {
        const before =
          states.get(opened - 1, closed) + states.get(opened - 1, closed - 1);
        let own = opened > 0 ? before : 0;

        if (closed === 0 && opened > 0) {
          own = states.get(opened - 1, 0);
        }

        if (place !== favourite) {
          own += states.get(opened, closed);
          own += closed > 0 ? states.get(opened, closed - 1) : 0;
        }

        next.set(opened, closed, own % kModulo);
      }
    }

    states = next;
  }

  let result = states.get(count, count);

  for (let factor = 2; factor <= count; factor++) {
    result = multiply(result, factor, kModulo);
  }

  return result;
}

console.log(ways());
