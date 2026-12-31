import { readTriple } from "../../../shared/shared.js";

function bestRoom(students, first, second) {
  const needed = 6 * students;
  if (first * second >= needed) {
    return [first, second];
  }
  if (first > second) {
    const [other, one] = bestRoom(students, second, first);

    return [one, other];
  }

  let best = [first, needed];

  for (let one = Math.max(1, first); ; one++) {
    const other = Math.max(second, Math.trunc((needed + one - 1) / one));

    if (one * other < best[0] * best[1]) {
      best = [one, other];
    }
    if (one * one >= needed) {
      return best;
    }
  }
}

const [students, a, b] = readTriple();
const [one, other] = bestRoom(students, a, b);

console.log(one * other);
console.log(one, other);
