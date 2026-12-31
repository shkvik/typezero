import { readInt } from "../../../shared/shared.js";

const first = readInt();
const second = readInt();
const most1 = readInt();
const most2 = readInt();
const cards = readInt();
const free = first * (most1 - 1) + second * (most2 - 1);
const teams = [
  { players: first, most: most1 },
  { players: second, most: most2 },
].sort((a, b) => a.most - b.most);

function main() {
  let left = cards;
  let thrown = 0;

  for (const { players, most } of teams) {
    if (most > 0) {
      const count = Math.min(players, Math.trunc(left / most));

      thrown += count;
      left -= count * most;
    }
  }

  console.log(`${Math.max(0, cards - free)} ${thrown}`);
}

main();
