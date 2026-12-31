import { readTriple } from "../../shared/shared.js";

const [side, x, y] = readTriple();

function square() {
  if (side <= 0 || y % side === 0) {
    return -1;
  }

  const row = Math.trunc(y / side);

  if (row < 2 || row % 2 === 1) {
    const before = row < 2 ? row : 4 + Math.trunc((row - 3) / 2) * 3;

    return 2 * Math.abs(x) < side ? before + 1 : -1;
  }

  if (x === 0 || Math.abs(x) >= side) {
    return -1;
  }

  return 2 + Math.trunc((row - 2) / 2) * 3 + (x < 0 ? 1 : 2);
}

console.log(square());
