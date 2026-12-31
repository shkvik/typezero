import { Table, readPair, readText } from "../../shared/shared.js";

const [size, moves] = readPair();
const text = readText();
const pair = readText();
const first = pair[0] ?? "";
const second = pair[1] ?? "";
const kNone = -1;

function raise(table, row, column, value) {
  if (row <= moves && value > table.get(row, column)) {
    table.set(row, column, value);
  }
}

function most() {
  if (first === second) {
    const own = [...text].filter((letter) => letter === first).length;
    const count = Math.min(size, own + moves);

    return Math.trunc((count * (count - 1)) / 2);
  }

  let states = new Table(moves + 1, size + 1, kNone);

  states.set(0, 0, 0);

  for (const letter of text) {
    const next = new Table(moves + 1, size + 1, kNone);
    const toFirst = letter === first ? 0 : 1;
    const toSecond = letter === second ? 0 : 1;

    for (let used = 0; used <= moves; used++) {
      for (let firsts = 0; firsts <= size; firsts++) {
        const own = states.get(used, firsts);

        if (own >= 0) {
          raise(next, used, firsts, own);
          raise(next, used + toFirst, firsts + 1, own);
          raise(next, used + toSecond, firsts, own + firsts);
        }
      }
    }

    states = next;
  }

  let best = 0;

  for (let used = 0; used <= moves; used++) {
    for (let firsts = 0; firsts <= size; firsts++) {
      best = Math.max(best, states.get(used, firsts));
    }
  }

  return best;
}

console.log(most());
