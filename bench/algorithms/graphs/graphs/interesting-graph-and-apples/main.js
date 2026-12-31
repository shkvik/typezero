import { readPair } from "../../../shared/shared.js";

const [count, edges] = readPair();
const degrees = new Array(count + 1).fill(0);
const parts = new Array(count + 1).fill(0).map((_, index) => index);
const added = [];

function join(from, to) {
  const own = parts[from];
  const other = parts[to];

  degrees[from] += 1;
  degrees[to] += 1;

  if (own === other) {
    return false;
  }

  for (let vertex = 1; vertex <= count; vertex++) {
    if (parts[vertex] === other) {
      parts[vertex] = own;
    }
  }

  return true;
}

function possible() {
  let cycles = 0;

  for (let edge = 0; edge < edges; edge++) {
    const [from, to] = readPair();

    cycles += join(from, to) ? 0 : 1;
  }

  if (degrees.some((degree) => degree > 2)) {
    return false;
  }

  return cycles === 0 || (cycles === 1 && edges === count);
}

function complete() {
  for (let from = 1; from <= count; from++) {
    for (let to = from + 1; to <= count; to++) {
      const free = degrees[from] < 2 && degrees[to] < 2;

      if (free && parts[from] !== parts[to]) {
        join(from, to);
        added.push(`${from} ${to}`);
      }
    }
  }

  const ends = [];

  for (let vertex = 1; vertex <= count; vertex++) {
    for (let left = degrees[vertex]; left < 2; left++) {
      ends.push(vertex);
    }
  }

  if (ends.length === 2) {
    added.push(ends.join(" "));
  }
}

if (possible()) {
  complete();
  console.log("YES");
  console.log(added.length);

  for (const edge of added) {
    console.log(edge);
  }
} else {
  console.log("NO");
}
