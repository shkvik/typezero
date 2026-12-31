import { Table, readInt, readInts } from "../../../shared/shared.js";

const kStep = 1000000;
const kNever = 1000000000000000;

const size = readInt();
const places = new Map();

for (let row = 0; row < size; row++) {
  for (const [column, value] of readInts().entries()) {
    places.set(value, row * size + column);
  }
}

function canMove(piece, rows, columns) {
  switch (piece) {
    case 0:
      return rows * columns === 2;
    case 1:
      return rows === columns;
    default:
      return rows === 0 || columns === 0;
  }
}

function distances() {
  const squares = size * size;
  const all = squares * 3;
  const table = new Table(all, all, kNever);

  for (let from = 0; from < all; from++) {
    for (let to = 0; to < all; to++) {
      const square = Math.trunc(from / 3);
      const other = Math.trunc(to / 3);

      if (square === other) {
        table.set(from, to, from === to ? 0 : kStep + 1);
      } else if (
        from % 3 === to % 3 &&
        size !== 0 &&
        canMove(
          from % 3,
          Math.abs(Math.trunc(square / size) - Math.trunc(other / size)),
          Math.abs((square % size) - (other % size)),
        )
      ) {
        table.set(from, to, kStep);
      }
    }
  }

  for (let middle = 0; middle < all; middle++) {
    for (let from = 0; from < all; from++) {
      const first = table.get(from, middle);
      if (first === kNever) {
        continue;
      }

      for (let to = 0; to < all; to++) {
        const through = first + table.get(middle, to);

        if (through < table.get(from, to)) {
          table.set(from, to, through);
        }
      }
    }
  }

  return table;
}

function solve() {
  const table = distances();
  let costs = [0, 0, 0];

  for (let value = 2; value <= size * size; value++) {
    const from = places.get(value - 1) ?? 0;
    const to = places.get(value) ?? 0;

    costs = [0, 1, 2].map((piece) => {
      const options = costs.map(
        (cost, before) => cost + table.get(from * 3 + before, to * 3 + piece),
      );

      return Math.min(kNever, ...options);
    });
  }

  return Math.min(kNever, ...costs);
}

const cost = solve();

console.log(Math.trunc(cost / kStep), cost % kStep);
