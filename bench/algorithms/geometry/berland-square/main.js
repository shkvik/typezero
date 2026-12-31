import { readInts } from "../../shared/shared.js";

const input = readInts();
const first = input[0];
const second = input[2];
const distance = Math.abs(input[1] - input[3]);

function meet(count, others) {
  let points = 0;
  let alone = 0;

  for (let radius = 1; radius <= count; radius++) {
    const nearest = Math.abs(distance - radius);
    const farthest = distance + radius;
    const from = Math.max(1, nearest);
    const to = Math.min(others, farthest);

    if (from > to) {
      alone++;
      continue;
    }

    points += 2 * (to - from + 1);
    points -= from === nearest ? 1 : 0;
    points -= to === farthest ? 1 : 0;
  }

  return { points, alone };
}

const own = meet(first, second);
const other = meet(second, first);
const joined = own.alone < first ? 1 : 0;

console.log(own.points + own.alone + other.alone + joined + 1);
