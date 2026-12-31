import { Table, readInt, readWords } from "../../../shared/shared.js";

const count = readInt();
const isRed = [];
const reds = [];
const blues = [];

for (let card = 0; card < count; card++) {
  const [color = "", red = "0", blue = "0"] = readWords();

  isRed.push(color === "R");
  reds.push(Number(red));
  blues.push(Number(blue));
}

const kWidth = 121;
const all = 1 << count;
const saved = new Table(all, kWidth, -1);

saved.set(0, 0, 0);

for (let mask = 0; mask < all; mask++) {
  let redCards = 0;
  let blueCards = 0;

  for (const [card, isOwn] of isRed.entries()) {
    if (((mask >> card) & 1) === 1) {
      redCards += isOwn ? 1 : 0;
      blueCards += isOwn ? 0 : 1;
    }
  }

  for (let red = 0; red < kWidth; red++) {
    const blue = saved.get(mask, red);

    if (blue < 0) {
      continue;
    }

    for (let card = 0; card < count; card++) {
      if (((mask >> card) & 1) === 0) {
        const goal = mask | (1 << card);
        const nextRed = red + Math.min(redCards, reds[card]);
        const nextBlue = blue + Math.min(blueCards, blues[card]);

        saved.set(goal, nextRed, Math.max(saved.get(goal, nextRed), nextBlue));
      }
    }
  }
}

const allReds = reds.reduce((sum, own) => sum + own, 0);
const allBlues = blues.reduce((sum, own) => sum + own, 0);

function main() {
  let best = allReds + allBlues;

  for (let red = 0; red < kWidth; red++) {
    const blue = saved.get(all - 1, red);

    if (blue >= 0) {
      best = Math.min(best, Math.max(allReds - red, allBlues - blue));
    }
  }

  console.log(best + count);
}

main();
