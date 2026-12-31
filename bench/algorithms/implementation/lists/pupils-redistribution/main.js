import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const first = readInts();
const second = readInts();

function exchanges() {
  let moves = 0;

  for (let mark = 1; mark <= 5; mark++) {
    const count = (group) => group.filter((one) => one === mark).length;
    const difference = Math.abs(count(first) - count(second));

    if (difference % 2 === 1) {
      return -1;
    }

    moves += Math.trunc(difference / 2);
  }

  return Math.trunc(moves / 2);
}

console.log(exchanges());
