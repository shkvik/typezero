import { Series } from "../../../shared/series.js";
import { Factorials, multiply, power, readInt } from "../../../shared/shared.js";

const MODULO = 998244353;
const count = readInt();
let size = 1;

while (size < count + 4) {
  size *= 2;
}

function times(one, other) {
  return multiply(one, other, MODULO);
}

function signed(value, index) {
  return index % 2 === 0 ? value : (MODULO - value) % MODULO;
}

const factorials = new Factorials(size + 4, MODULO);
const inverses = [1];

for (let index = 1; index <= size + 4; index++) {
  inverses.push(times(inverses[index - 1], power(index, MODULO - 2, MODULO)));
}

const series = new Series(2 * size, MODULO);
const slope = [];
const log = [];
const bend = [];
const share = [];

for (let index = 0; index < size; index++) {
  slope.push(MODULO - inverses[index + 2]);
  log.push(signed(times(factorials.of(index), inverses[index + 1]), index));
  bend.push(signed(times(factorials.of(index + 1), inverses[index + 2]), index + 1));
  share.push(signed(1, index));
}

const first = series.inverse(slope, size);
const grown = series.power(log, -count - 1, size);
const second = series.product(series.product(grown, series.inverse(bend, size), size), share, size);
const scaled = [];
const signs = [];

for (let place = 0; place <= count; place++) {
  const value = first[place + 1] - second[place + 1] - (place === 0 ? 1 : 0);

  scaled.push(times(((value % MODULO) + MODULO) % MODULO, factorials.of(place)));
  signs.push(signed(inverses[place], place));
}

const moved = series.product(scaled.reverse(), signs, size);
const answers = [];

for (let place = 0; place < count; place++) {
  answers.push(times(times(moved[count - place], inverses[place]), factorials.of(count)));
}

console.log(answers.join(" "));
