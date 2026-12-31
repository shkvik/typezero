// What the solutions in Node share: reading the input, powers modulo a number, binomials.
import { readFileSync } from "node:fs";

const lines = readFileSync(0, "utf8").split("\n");
let next = 0;

/** The next line as it is; undefined at the end of the input. */
export function readLine() {
  return lines[next++];
}

export function readText() {
  return (lines[next++] ?? "").trim();
}

export function readWords() {
  return readText()
    .split(" ")
    .filter((word) => word !== "");
}

export function readInts() {
  return readWords().map(Number);
}

export function readInt() {
  return readInts()[0] ?? 0;
}

export function readPair() {
  const [first = 0, second = 0] = readInts();

  return [first, second];
}

export function readTriple() {
  const [first = 0, second = 0, third = 0] = readInts();

  return [first, second, third];
}

/** The product modulo a number. It does not fit into a double, so the second factor is taken in two parts. */
export function multiply(first, second, modulo) {
  const high = Math.floor(second / 65536);
  const low = second - high * 65536;

  return (((first * high) % modulo) * 65536 + first * low) % modulo;
}

export function power(base, exponent, modulo) {
  let result = 1 % modulo;
  let square = base % modulo;

  for (let left = exponent; left > 0; left = Math.floor(left / 2)) {
    if (left % 2 === 1) {
      result = multiply(result, square, modulo);
    }

    square = multiply(square, square, modulo);
  }

  return result;
}

export class Factorials {
  constructor(size, modulo) {
    this.modulo = modulo;
    this.direct = [1];
    this.inverse = [];

    for (let index = 1; index <= size; index++) {
      this.direct.push(multiply(this.direct[index - 1], index, modulo));
    }

    let last = power(this.direct[size], modulo - 2, modulo);

    for (let index = size; index >= 0; index--) {
      this.inverse.push(last);
      last = multiply(last, index, modulo);
    }

    this.inverse.reverse();
  }

  of(size) {
    return this.direct[size];
  }

  /** Ways to take some of all the things in order. */
  arrange(all, taken) {
    if (taken < 0 || taken > all) {
      return 0;
    }

    return multiply(this.direct[all], this.inverse[all - taken], this.modulo);
  }

  /** Ways to take some of all the things in any order. */
  choose(all, taken) {
    if (taken < 0 || taken > all) {
      return 0;
    }

    return multiply(this.arrange(all, taken), this.inverse[taken], this.modulo);
  }
}

/** A table of numbers in one array; a cell outside of it is 0. */
export class Table {
  constructor(rows, columns, value) {
    this.columns = columns;
    this.cells = new Array(rows * columns).fill(value);
  }

  get(row, column) {
    return this.cells[row * this.columns + column] ?? 0;
  }

  set(row, column, value) {
    this.cells[row * this.columns + column] = value;
  }

  add(row, column, value) {
    this.cells[row * this.columns + column] += value;
  }
}

/** The same for numbers that do not fit into a double. */
export function readBigInts() {
  return readWords().map(BigInt);
}

export function readBigInt() {
  return readBigInts()[0] ?? 0n;
}

export function readBigPair() {
  const [first = 0n, second = 0n] = readBigInts();

  return [first, second];
}

export function readBigTriple() {
  const [first = 0n, second = 0n, third = 0n] = readBigInts();

  return [first, second, third];
}

export function maxBig(...numbers) {
  return numbers.reduce((best, number) => (number > best ? number : best));
}

export function minBig(...numbers) {
  return numbers.reduce((best, number) => (number < best ? number : best));
}

export function absBig(number) {
  return number < 0n ? -number : number;
}

export function powerBig(base, exponent, modulo) {
  let result = 1n % modulo;
  let square = base % modulo;

  for (let left = exponent; left > 0n; left /= 2n) {
    if (left % 2n === 1n) {
      result = (result * square) % modulo;
    }

    square = (square * square) % modulo;
  }

  return result;
}
