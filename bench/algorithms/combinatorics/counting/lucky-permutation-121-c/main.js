import { readPair } from "../../../shared/shared.js";

const [size, order] = readPair();
const lucky = [];

function build(value, digits) {
  if (digits > 0) {
    lucky.push(value);
  }

  if (digits < 10) {
    build(value * 10 + 4, digits + 1);
    build(value * 10 + 7, digits + 1);
  }
}

build(0, 0);

function count() {
  const tail = Math.min(size, 13);
  const start = size - tail;
  const left = new Array(tail).fill(0).map((_, index) => start + index + 1);
  let ways = 1;

  for (let factor = 2; factor <= tail; factor++) {
    ways *= factor;
  }

  if (order > ways) {
    return -1;
  }

  let result = lucky.filter((number) => number <= start).length;
  let rest = order - 1;

  for (let place = start + 1; place <= size; place++) {
    ways = Math.trunc(ways / Math.max(1, left.length));

    const index = Math.trunc(rest / Math.max(1, ways));
    const number = left[index];

    rest %= Math.max(1, ways);
    left.splice(index, 1);

    if (lucky.includes(place) && lucky.includes(number)) {
      result++;
    }
  }

  return result;
}

console.log(count());
