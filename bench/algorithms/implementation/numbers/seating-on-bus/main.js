import { readPair } from "../../../shared/shared.js";

const [rows, people] = readPair();
const order = [];

for (let seat = 1; seat <= 2 * rows; seat++) {
  if (seat + 2 * rows <= people) {
    order.push(seat + 2 * rows);
  }

  if (seat <= people) {
    order.push(seat);
  }
}

console.log(order.join(" "));
