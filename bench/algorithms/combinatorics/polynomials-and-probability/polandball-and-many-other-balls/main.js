import { Series } from "../../../shared/series.js";
import { readPair } from "../../../shared/shared.js";

const MODULO = 998244353;
const [balls, groups] = readPair();
let size = 2;

while (size <= groups) {
  size *= 2;
}

const series = new Series(2 * size, MODULO);
/** The ways for so many balls and for one ball less, by the number of groups. */
let now = new Float64Array(size);
let before = new Float64Array(size);

now[0] = 1;
now[1] = 1;
before[0] = 1;

for (const bit of balls.toString(2).slice(1)) {
  const square = series.product(now, now, size);
  const old = series.product(before, before, size);
  const both = series.product(now, before, size);

  now = square.map((value, place) => (value + (old[place - 1] ?? 0)) % MODULO);
  before = both.map((value, place) => (2 * value - old[place] - (old[place - 1] ?? 0) + 2 * MODULO) % MODULO);

  if (bit === "1") {
    const next = now.map((value, place) => (value + (now[place - 1] ?? 0) + (before[place - 1] ?? 0)) % MODULO);

    before = now;
    now = next;
  }
}

console.log(now.slice(1, groups + 1).join(" "));
