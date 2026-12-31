import { readInt, readWords } from "../../shared/shared.js";

readInt();

const cards = [...new Set(readWords())];

function main() {
  let best = 10;

  for (let mask = 0; mask < 1024; mask++) {
    const seen = cards.map((card) => {
      const color = "RGBYW".indexOf(card.slice(0, 1));
      const value = 4 + "12345".indexOf(card.slice(1)) + 1;
      const first = ((mask >> Math.max(0, color)) & 1) === 1 ? color : -1;
      const second = ((mask >> value) & 1) === 1 ? value : -1;

      return `${first} ${second}`;
    });
    let hints = 0;

    for (let rest = mask; rest > 0; rest = Math.trunc(rest / 2)) {
      hints += rest % 2;
    }

    if (new Set(seen).size === cards.length) {
      best = Math.min(best, hints);
    }
  }

  console.log(best);
}

main();
