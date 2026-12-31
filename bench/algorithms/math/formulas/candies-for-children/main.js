import { readInts } from "../../../shared/shared.js";

const [size = 1, from = 1, to = 1, candies = 1] = readInts();
const last = ((to - from + size) % Math.max(1, size)) + 1;

function byCount() {
  for (let sweet = size; sweet >= 0; sweet--) {
    const circle = size + sweet;

    if (circle <= 0) {
      continue;
    }

    const rest = ((candies - 1) % circle) + 1;

    for (const inside of [rest - last, rest - last + 1]) {
      const isLastSweet = inside > rest - last;
      const outside = sweet - inside;

      if (
        inside >= (isLastSweet ? 1 : 0) &&
        inside <= last &&
        outside >= 0 &&
        outside <= size - last
      ) {
        return sweet;
      }
    }
  }

  return -1;
}

function byCircles() {
  let best = -1;

  for (let circles = 0; circles * size <= candies; circles++) {
    for (const extra of [0, 1]) {
      const left = candies - circles * size - last + extra;

      if (left < extra) {
        continue;
      }

      let sweet = Math.trunc((left + size - last) / (circles + 1));

      if (circles > 0) {
        sweet = Math.min(sweet, Math.trunc((left - extra) / circles));
      }

      const inside = left - circles * sweet;

      if (inside >= extra && inside <= last && sweet >= inside) {
        best = Math.max(best, sweet);
      }
    }
  }

  return best;
}

console.log(size <= 2000000 ? byCount() : byCircles());
