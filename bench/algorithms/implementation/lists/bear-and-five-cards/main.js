import { readInts } from "../../../shared/shared.js";

const cards = readInts();
const total = cards.reduce((sum, card) => sum + card, 0);

function main() {
  let best = total;

  for (const card of cards) {
    const count = cards.filter((other) => other === card).length;

    if (count >= 2) {
      best = Math.min(best, total - Math.min(3, count) * card);
    }
  }

  console.log(best);
}

main();
