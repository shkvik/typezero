import { readInt, readPair, readText } from "../../../shared/shared.js";

const [rows, columns] = readPair();
const cells = [];
const things = [];
const starts = [];

for (let row = 0; row < rows; row++) {
  for (const [column, letter] of [...readText()].entries()) {
    if (letter === "B" || "12345678".includes(letter)) {
      things.push({ row, column, kind: letter });
    } else if (letter === "S") {
      starts.push(row * columns + column);
    }

    cells.push(letter);
  }
}

const count = things.filter(({ kind }) => kind !== "B").length;
const prices = new Map();

for (let index = 1; index <= count; index++) {
  prices.set(String(index), readInt());
}

const masks = 1 << things.length;
const steps = new Array(rows * columns * masks).fill(-1);
const queue = [starts[0] * masks];

steps[queue[0]] = 0;

function crossed(row, column) {
  let mask = 0;

  for (const [index, thing] of things.entries()) {
    if (thing.row === row && thing.column < column) {
      mask |= 1 << index;
    }
  }

  return mask;
}

for (let head = 0; head < queue.length; head++) {
  const state = queue[head];
  const place = Math.trunc(state / Math.max(1, masks));
  const mask = state % Math.max(1, masks);
  const row = Math.trunc(place / Math.max(1, columns));
  const column = place % Math.max(1, columns);

  for (const [stepRow, stepColumn] of [
    [0, 1],
    [1, 0],
    [0, -1],
    [-1, 0],
  ]) {
    const nextRow = row + (stepRow ?? 0);
    const nextColumn = column + (stepColumn ?? 0);

    if (
      nextRow < 0 ||
      nextRow >= rows ||
      nextColumn < 0 ||
      nextColumn >= columns
    ) {
      continue;
    }

    const cell = cells[nextRow * columns + nextColumn] ?? "#";

    if (cell !== "." && cell !== "S") {
      continue;
    }

    const change =
      nextRow === row ? 0 : crossed(Math.min(row, nextRow), column);
    const next = (nextRow * columns + nextColumn) * masks + (mask ^ change);

    if (steps[next] === -1) {
      steps[next] = steps[state] + 1;
      queue.push(next);
    }
  }
}

function main() {
  let best = 0;

  for (let mask = 0; mask < masks; mask++) {
    const spent = steps[starts[0] * masks + mask];
    const inside = things.filter((_, index) => ((mask >> index) & 1) === 1);

    if (spent < 0 || inside.some(({ kind }) => kind === "B")) {
      continue;
    }

    const value = inside.reduce(
      (sum, { kind }) => sum + (prices.get(kind) ?? 0),
      0,
    );

    best = Math.max(best, value - spent);
  }

  console.log(best);
}

main();
