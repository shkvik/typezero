import { readPair } from "../../shared/shared.js";

class Vector {
  constructor(x, y) {
    this.x = x;
    this.y = y;
  }

  turned() {
    return new Vector(this.y, -this.x);
  }

  minus(other) {
    return new Vector(this.x - other.x, this.y - other.y);
  }

  dot(other) {
    return this.x * other.x + this.y * other.y;
  }

  isMadeOf(step) {
    const size = step.dot(step);
    if (size === 0) {
      return this.x === 0 && this.y === 0;
    }

    return this.dot(step) % size === 0 && this.dot(step.turned()) % size === 0;
  }
}

function readVector() {
  const [x, y] = readPair();

  return new Vector(x, y);
}

function isPossible(start, to, step) {
  let from = start;
  let isFound = false;

  for (let turn = 0; turn < 4; turn++) {
    isFound ||= to.minus(from).isMadeOf(step);
    from = from.turned();
  }

  return isFound;
}

const from = readVector();
const to = readVector();
const step = readVector();

console.log(isPossible(from, to, step) ? "YES" : "NO");
