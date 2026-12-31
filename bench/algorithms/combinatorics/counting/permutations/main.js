import { readPair, readText } from "../../../shared/shared.js";

const [count, size] = readPair();
const numbers = [];

for (let index = 0; index < count; index++) {
  numbers.push(readText());
}

function smallest(order) {
  if (order.length === size) {
    const values = numbers.map((number) =>
      Number(order.map((place) => number.at(place) ?? "").join("")),
    );

    return Math.max(0, ...values) - Math.min(100000000, ...values);
  }

  let best = 100000000;

  for (let place = 0; place < size; place++) {
    if (!order.includes(place)) {
      best = Math.min(best, smallest([...order, place]));
    }
  }

  return best;
}

console.log(smallest([]));
