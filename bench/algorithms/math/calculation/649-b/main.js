import { readPair, readTriple } from "../../../shared/shared.js";

const [porches = 1, floors = 1, flats = 1] = readTriple();
const [from, to] = readPair();

function climb(count) {
  return Math.min(5 * count, count + 10);
}

if (porches > 0 && floors > 0 && flats > 0) {
  const first = Math.trunc((from - 1) / (floors * flats));
  const second = Math.trunc((to - 1) / (floors * flats));
  const low = Math.trunc((from - 1) / flats) % floors;
  const high = Math.trunc((to - 1) / flats) % floors;

  if (first === second) {
    console.log(climb(Math.abs(low - high)));
  } else {
    const gap = Math.abs(first - second);
    const walk = 15 * Math.min(gap, porches - gap);

    console.log(climb(low) + walk + climb(high));
  }
}
