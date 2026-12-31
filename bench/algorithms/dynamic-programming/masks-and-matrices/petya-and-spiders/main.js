import { Table, readPair } from "../../../shared/shared.js";

const [first, second] = readPair();
const width = Math.min(first, second);
const height = Math.max(first, second);
const masks = 1 << width;
const full = masks - 1;

function ones(mask) {
  let count = 0;

  for (let rest = mask; rest > 0; rest = Math.trunc(rest / 2)) {
    count += rest % 2;
  }

  return count;
}

function main() {
  let costs = new Table(masks, masks, 1000);

  for (let mask = 0; mask < masks; mask++) {
    costs.set(0, mask, ones(mask));
  }

  for (let row = 0; row < height; row++) {
    const next = new Table(masks, masks, 1000);

    for (let above = 0; above < masks; above++) {
      for (let own = 0; own < masks; own++) {
        const cost = costs.get(above, own);
        const near = above | own | (own << 1) | (own >> 1);

        for (let below = 0; below < masks; below++) {
          if (((near | below) & full) === full) {
            const sum = cost + ones(below);

            next.set(own, below, Math.min(next.get(own, below), sum));
          }
        }
      }
    }

    costs = next;
  }

  let best = 1000;

  for (let mask = 0; mask < masks; mask++) {
    best = Math.min(best, costs.get(mask, 0));
  }

  console.log(width * height - best);
}

main();
