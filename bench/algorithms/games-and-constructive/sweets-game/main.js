import { readWords } from "../../shared/shared.js";

const cells = [];

for (let z = -2; z <= 2; z++) {
  let x = Math.max(-2, -2 - z);

  for (const word of readWords()) {
    cells.push({ x, z, isFull: word === "O" });
    x++;
  }
}

function movesAlong(line) {
  const lines = new Map();

  cells.forEach((cell, index) => {
    const key = line(cell);
    const known = lines.get(key);

    if (known === undefined) {
      lines.set(key, [index]);
    } else {
      known.push(index);
    }
  });

  const moves = [];

  for (const places of lines.values()) {
    for (let from = 0; from < places.length; from++) {
      let move = 0;

      for (const place of places.slice(from)) {
        move |= 1 << place;
        moves.push(move);
      }
    }
  }

  return moves;
}

const moves = new Set([
  ...movesAlong((cell) => cell.z),
  ...movesAlong((cell) => cell.x),
  ...movesAlong((cell) => cell.x + cell.z),
]);

function isWon(target) {
  const wins = [];
  const all = [...moves];

  for (let mask = 0; mask <= target; mask++) {
    wins.push(
      all.some((move) => (mask & move) === move && wins[mask ^ move] === false),
    );
  }

  return wins[target] ?? false;
}

const start = cells.reduce(
  (mask, cell, index) => mask | (cell.isFull ? 1 << index : 0),
  0,
);

console.log(isWon(start) ? "Karlsson" : "Lillebror");
