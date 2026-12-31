import { readInt, readPair } from "../../../shared/shared.js";

const count = readInt();
const friends = new Set();

for (let index = 0; index < count; index++) {
  const [first, second] = readPair();

  friends.add(`${first} ${second}`);
  friends.add(`${second} ${first}`);
}

function hasTrio(isKnown) {
  const same = (first, second) => friends.has(`${first} ${second}`) === isKnown;

  for (let a = 1; a <= 5; a++) {
    for (let b = a + 1; b <= 5; b++) {
      for (let c = b + 1; c <= 5; c++) {
        if (same(a, b) && same(b, c) && same(a, c)) {
          return true;
        }
      }
    }
  }

  return false;
}

console.log(hasTrio(true) || hasTrio(false) ? "WIN" : "FAIL");
