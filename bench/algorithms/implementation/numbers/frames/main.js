import { readInts } from "../../../shared/shared.js";

const [count = 0, width = 1, first = 0, last = 0] = readInts();

function frames() {
  if (width <= 0) {
    return 0;
  }

  const rows = Math.trunc((last - 1) / width) - Math.trunc((first - 1) / width);
  const left = (first - 1) % width;
  const right = last === count ? width - 1 : (last - 1) % width;
  const isWhole = left === 0 && right === width - 1;

  if (rows === 0 || isWhole) {
    return 1;
  }

  const isHalf = left === 0 || right === width - 1;

  return isHalf || rows === 1 || left === right + 1 ? 2 : 3;
}

console.log(frames());
