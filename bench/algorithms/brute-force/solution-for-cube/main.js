import { readInts } from "../../shared/shared.js";

const colors = readInts();
const turns = [
  [6, 2, 23, 10, 8, 4, 21, 12],
  [5, 1, 24, 9, 7, 3, 22, 11],
  [5, 13, 21, 17, 6, 14, 22, 18],
  [7, 15, 23, 19, 8, 16, 24, 20],
  [3, 17, 10, 16, 4, 19, 9, 14],
  [2, 13, 11, 20, 1, 15, 12, 18],
];

function isSolved(state) {
  return state.every((color, index) => color === state[index - (index % 4)]);
}

function turned(turn, shift) {
  const state = colors.slice();

  for (const [index, place] of turn.entries()) {
    const start = index - (index % 4);
    const goal = turn[start + ((index + shift) % 4)];

    state[goal - 1] = colors[place - 1];
  }

  return state;
}

const canSolve = turns.some(
  (turn) => isSolved(turned(turn, 1)) || isSolved(turned(turn, 3)),
);

console.log(canSolve ? "YES" : "NO");
