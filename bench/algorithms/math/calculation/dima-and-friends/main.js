import { readInt, readInts } from "../../../shared/shared.js";

const friends = readInt();
const fingers = readInts().reduce((sum, count) => sum + count, 0);

function main() {
  let ways = 0;

  for (let own = 1; own <= 5; own++) {
    if ((fingers + own) % (Math.max(0, friends) + 1) !== 1) {
      ways++;
    }
  }

  console.log(ways);
}

main();
