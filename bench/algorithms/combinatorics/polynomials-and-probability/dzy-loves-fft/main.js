import { readTriple } from "../../../shared/shared.js";

const [size, ones, seed] = readTriple();
const state = [seed];

function nextIndex(limit) {
  const value = (state[0] * 37 + 10007) % 1000000007;

  state[0] = value;

  return limit > 0 ? value % limit : 0;
}

function shuffle(list) {
  for (let index = 0; index < list.length; index++) {
    const other = nextIndex(index + 1);
    const own = list[index];

    list[index] = list[other];
    list[other] = own;
  }
}

const a = [];
const b = [];

for (let index = 0; index < size; index++) {
  a.push(index + 1);
  b.push(index < ones ? 1 : 0);
}

shuffle(a);
shuffle(b);

const places = new Array(size + 1).fill(0);
const marked = [];

for (const [index, value] of a.entries()) {
  places[value] = index;

  if (b[index] === 1) {
    marked.push(index);
  }
}

function largest(index) {
  for (let value = size; value > Math.max(0, size - 40); value--) {
    const place = places[value];

    if (place <= index && b[index - place] === 1) {
      return value;
    }
  }

  let best = 0;

  for (const place of marked) {
    if (place > index) {
      break;
    }

    best = Math.max(best, a[index - place]);
  }

  return best;
}

console.log(a.map((_, index) => largest(index)).join("\n"));
