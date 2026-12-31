import { readPair, readText } from "../../shared/shared.js";

const [length, wanted] = readPair();
const text = readText();
const last = new Map();

function together() {
  const result = new Array(length + 1).fill(0);

  for (const [, counts] of last) {
    for (const [size, count] of counts.entries()) {
      result[size] = Math.min(wanted, result[size] + count);
    }
  }

  return result;
}

for (const letter of text) {
  const before = together();

  before.unshift(1);
  before.pop();
  before[1] = 1;
  before[0] = 0;
  last.set(letter, before);
}

const counts = together();

function main() {
  let left = wanted;
  let price = 0;

  counts[0] = 1;

  for (let size = length; size >= 0; size--) {
    const taken = Math.min(left, counts[size]);

    price += taken * (length - size);
    left -= taken;
  }

  console.log(left > 0 ? -1 : price);
}

main();
