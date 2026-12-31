import { readText } from "../../shared/shared.js";

const kModulo = 998244353;
const kAlice = [1, 0, 3, 0];
const kBob = [2, 3, 0, 0];
const text = readText();
const middle = 2 * text.length + 4;

function stateOf(tuple, start) {
  return (tuple >> (2 * start)) & 3;
}

function cycleOf(tuple) {
  let state = 0;

  for (let step = 0; step < 4; step++) {
    state = stateOf(tuple, state);
  }

  let mask = 0;

  while (((mask >> state) & 1) === 0) {
    mask |= 1 << state;
    state = stateOf(tuple, state);
  }

  return mask;
}

function step(tuple, cycle, isAlice) {
  let next = 0;
  let gain = 0;

  for (let start = 0; start < 4; start++) {
    const state = stateOf(tuple, start);
    const after = (isAlice ? kAlice : kBob)[state] ?? 0;

    next |= after << (2 * start);

    if (after === 0 && ((cycle >> start) & 1) === 1) {
      gain += isAlice ? 1 : -1;
    }
  }

  return { tuple: next, gain };
}

const answers = [0, 0, 0];

for (let cycle = 1; cycle < 16; cycle++) {
  const width = 2 * middle + 1;
  let ways = new Map([[0b11100100, new Array(width).fill(0)]]);
  const first = ways.get(0b11100100);

  if (first !== undefined) {
    if (middle >= 0 && middle < first.length) {
      first[middle] = 1;
    }
  }

  for (const letter of text) {
    const next = new Map();

    for (const [tuple, counts] of ways) {
      for (const isAlice of [true, false]) {
        if (letter === (isAlice ? "b" : "a")) {
          continue;
        }

        const moved = step(tuple, cycle, isAlice);

        if (!next.has(moved.tuple)) {
          next.set(moved.tuple, new Array(width).fill(0));
        }

        const row = next.get(moved.tuple);

        for (const [place, count] of counts.entries()) {
          if (row !== undefined && count !== 0) {
            if (place + moved.gain >= 0 && place + moved.gain < row.length) {
              row[place + moved.gain] += count % kModulo;
            }
          }
        }
      }
    }

    ways = next;
  }

  for (const [tuple, counts] of ways) {
    if (cycleOf(tuple) !== cycle) {
      continue;
    }

    for (const [place, count] of counts.entries()) {
      const kind = place > middle ? 0 : place === middle ? 1 : 2;

      if (kind >= 0 && kind < answers.length) {
        answers[kind] = ((answers[kind] ?? 0) + count) % kModulo;
      }
    }
  }
}

console.log(answers.join("\n"));
