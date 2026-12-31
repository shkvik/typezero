import { readInt } from "../../shared/shared.js";

function winningSplit(stones) {
  const values = [0];
  const prefixes = [0];

  for (let pile = 1; pile <= stones; pile++) {
    const reached = new Set();

    for (
      let parts = 2;
      Math.trunc((parts * (parts + 1)) / 2) <= pile;
      parts++
    ) {
      const rest = pile - Math.trunc((parts * (parts - 1)) / 2);
      if (rest % parts !== 0) {
        continue;
      }

      const smallest = Math.trunc(rest / parts);
      const xor = prefixes[smallest + parts - 1] ^ prefixes[smallest - 1];

      if (pile === stones && xor === 0) {
        return parts;
      }

      reached.add(xor);
    }

    let value = 0;

    while (reached.has(value)) {
      value++;
    }

    values.push(value);
    prefixes.push(prefixes[pile - 1] ^ value);
  }

  return -1;
}

console.log(winningSplit(readInt()));
