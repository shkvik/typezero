import { readWords } from "../../shared/shared.js";

const hand = readWords();

function main() {
  let best = 3;

  for (const suit of "mps") {
    const has = (rank) =>
      hand.filter((tile) => tile === `${rank}${suit}`).length;

    for (let rank = 1; rank <= 9; rank++) {
      best = Math.min(best, 3 - has(rank));

      if (rank <= 7) {
        const kinds = [rank, rank + 1, rank + 2].filter((one) => has(one) > 0);

        best = Math.min(best, 3 - kinds.length);
      }
    }
  }

  console.log(Math.max(0, best));
}

main();
