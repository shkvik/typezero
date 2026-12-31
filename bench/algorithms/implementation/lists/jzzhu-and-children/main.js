import { readInts, readPair } from "../../../shared/shared.js";

const [count, gift] = readPair();
const wishes = readInts();

function main() {
  let last = 0;
  let most = 0;

  for (let index = 0; index < count; index++) {
    const rounds = Math.trunc((wishes[index] + gift - 1) / Math.max(1, gift));

    if (rounds >= most) {
      most = rounds;
      last = index + 1;
    }
  }

  console.log(last);
}

main();
