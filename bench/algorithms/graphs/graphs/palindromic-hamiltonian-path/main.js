import { readPair, readTriple } from "../../../shared/shared.js";

const [size, edges, letters] = readTriple();
const near = new Array(size).fill(0);
/** The vertices that stand at the same distance from the ends of the path. */
const pairs = [];
const good = new Set();
let total = 0;

for (let edge = 0; edge < edges; edge++) {
  const [from, to] = readPair();

  near[from - 1] |= 1 << (to - 1);
  near[to - 1] |= 1 << (from - 1);
}

function linked(one, other) {
  return ((near[one] >> other) & 1) === 1;
}

function split(free) {
  if (free === 0) {
    if (isWalkable()) {
      merge(0, 0, 0, 1);
    }

    return;
  }

  const left = 31 - Math.clz32(free & -free);

  for (let right = left + 1; right < size; right++) {
    if (((free >> right) & 1) === 1) {
      pairs.push([left, right]);
      split(free ^ (1 << left) ^ (1 << right));
      pairs.pop();
    }
  }
}

/** The pairs that can stand next to this one. */
function links([left, right]) {
  let result = 0;

  for (const [index, [first, second]] of pairs.entries()) {
    const straight = linked(left, first) && linked(right, second);
    const across = linked(left, second) && linked(right, first);

    if (straight || across) {
      result |= 1 << index;
    }
  }

  return result;
}

function isWalkable() {
  const all = 1 << pairs.length;
  const ends = new Array(all).fill(0);
  const own = pairs.map(links);

  for (const [index, [left, right]] of pairs.entries()) {
    if (linked(left, right)) {
      ends[1 << index] = 1 << index;
    }
  }

  for (let mask = 1; mask < all; mask++) {
    let next = 0;

    for (const [index, link] of own.entries()) {
      if (((ends[mask] >> index) & 1) === 1) {
        next |= link;
      }
    }

    for (let index = 0; index < pairs.length; index++) {
      if ((((next & ~mask) >> index) & 1) === 1) {
        ends[mask | (1 << index)] |= 1 << index;
      }
    }
  }

  return ends[all - 1] !== 0;
}

/** Gives letters to the pairs: some of the known ones or a new one. */
function merge(pair, classes, code, ways) {
  if (pair === pairs.length) {
    if (!good.has(code)) {
      good.add(code);
      total += ways;
    }

    return;
  }

  const [left, right] = pairs[pair];

  for (let kind = 0; kind <= classes; kind++) {
    const next = code + kind * (8 ** left + 8 ** right);

    if (kind < classes) {
      merge(pair + 1, classes, next, ways);
    } else if (classes < letters) {
      merge(pair + 1, classes + 1, next, ways * (letters - classes));
    }
  }
}

split((1 << size) - 1);
console.log(total);
