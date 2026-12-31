import { readInt, readInts } from "../../../shared/shared.js";

const count = readInt();
const wanted = readInts();
const kYear = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

function main() {
  let isPossible = false;

  for (let start = 0; start < 12; start++) {
    for (let leap = -1; leap < 4; leap++) {
      let isSame = true;

      for (let index = 0; index < count; index++) {
        const month = start + index;
        const isLeap = Math.trunc(month / 12) === leap && month % 12 === 1;

        if (kYear[month % 12] + (isLeap ? 1 : 0) !== wanted[index]) {
          isSame = false;
        }
      }

      isPossible ||= isSame;
    }
  }

  console.log(isPossible ? "Yes" : "No");
}

main();
