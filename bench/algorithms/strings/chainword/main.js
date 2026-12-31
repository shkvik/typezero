import { multiply, readPair, readText } from "../../shared/shared.js";

const kModulo = 998244353;
const [count, length] = readPair();
const goals = [new Array(26).fill(-1)];
const ends = [0];

for (let index = 0; index < count; index++) {
  let node = 0;

  for (const letter of readText()) {
    const place = "abcdefghijklmnopqrstuvwxyz".indexOf(letter);
    const next = (goals[node] ?? [])[place];

    if (next >= 0) {
      node = next;
    } else {
      (goals[node] ?? [])[place] = goals.length;
      node = goals.length;
      goals.push(new Array(26).fill(-1));
      ends.push(0);
    }
  }

  ends[node] = 1;
}

const places = new Map([[0, 0]]);
const states = [0];
const edges = [];

function placeOf(one, other) {
  const code = Math.min(one, other) * 64 + Math.max(one, other);
  const ready = places.get(code);

  if (ready !== undefined) {
    return ready;
  }

  const place = states.length;

  places.set(code, place);
  states.push(code);

  return place;
}

for (let head = 0; head < states.length; head++) {
  const code = states[head];

  for (let letter = 0; letter < 26; letter++) {
    const one = (goals[Math.trunc(code / 64)] ?? [])[letter];
    const other = (goals[code % 64] ?? [])[letter];

    if (one < 0 || other < 0) {
      continue;
    }

    const isFirst = ends[one] === 1;
    const isSecond = ends[other] === 1;

    edges.push([head, placeOf(one, other)]);

    if (isFirst) {
      edges.push([head, placeOf(0, other)]);
    }

    if (isSecond) {
      edges.push([head, placeOf(one, 0)]);
    }

    if (isFirst && isSecond) {
      edges.push([head, 0]);
    }
  }
}

const size = states.length;

function product(one, other) {
  const result = new Array(size * size).fill(0);

  for (let row = 0; row < size; row++) {
    for (let middle = 0; middle < size; middle++) {
      const value = one[row * size + middle];

      if (value === 0) {
        continue;
      }

      for (let column = 0; column < size; column++) {
        const cell = row * size + column;
        const sum =
          result[cell] +
          multiply(
            value,
            other[multiply(middle, size, kModulo) + column],
            kModulo,
          );

        result[cell] = sum % kModulo;
      }
    }
  }

  return result;
}

function main() {
  let square = new Array(size * size).fill(0);
  let row = new Array(size).fill(0);

  row[0] = 1;

  for (const edge of edges) {
    square[edge[0] * size + edge[1]] += 1;
  }

  for (let left = length; left > 0; left = Math.trunc(left / 2)) {
    if (left % 2 === 1) {
      const next = new Array(size).fill(0);

      for (const [from, value] of row.entries()) {
        for (let to = 0; to < size; to++) {
          const sum =
            next[to] +
            multiply(
              value,
              square[multiply(from, size, kModulo) + to],
              kModulo,
            );

          next[to] = sum % kModulo;
        }
      }

      row = next;
    }

    if (left > 1) {
      square = product(square, square);
    }
  }

  console.log(row[0]);
}

main();
