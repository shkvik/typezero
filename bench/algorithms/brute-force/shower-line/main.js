import { readInts } from "../../shared/shared.js";

const rows = [readInts(), readInts(), readInts(), readInts(), readInts()];
const both = (one, other) =>
  (rows[one] ?? [])[other] + (rows[other] ?? [])[one];

function happiest(order) {
  if (order.length === 5) {
    const [a = 0, b = 0, c = 0, d = 0, e = 0] = order;

    return both(a, b) + both(b, c) + 2 * both(c, d) + 2 * both(d, e);
  }

  let best = 0;

  for (let person = 0; person < 5; person++) {
    if (!order.includes(person)) {
      best = Math.max(best, happiest([...order, person]));
    }
  }

  return best;
}

console.log(happiest([]));
