import { readPair } from "../../../shared/shared.js";

function rootUp(value) {
  let root = Math.trunc(Math.floor(Math.sqrt(value)));

  while (root * root < value) {
    root++;
  }
  while (root > 0 && (root - 1) * (root - 1) >= value) {
    root--;
  }

  return root;
}

function solve(n, m) {
  const changes = new Array(2 * n + 2).fill(0);
  let irrational = 0;

  for (let b = 1; b <= n; b++) {
    const lowest = Math.max(0, b * b - m);
    const from = rootUp(lowest);
    const squares = b - from;

    irrational += b * b - lowest - squares;

    if (squares > 0) {
      changes[1] += 1;
      changes[b - from + 1] += -1;
      changes[b + from] += 1;
      changes[2 * b] += -1;
    }
  }

  let covered = 0;
  let whole = 0;

  for (const change of changes) {
    covered += change;
    whole += covered > 0 ? 1 : 0;
  }

  return 2 * irrational + whole;
}

const [n, m] = readPair();

console.log(solve(n, m));
