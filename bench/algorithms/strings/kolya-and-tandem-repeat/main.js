import { readInt, readText } from "../../shared/shared.js";

const text = readText();
const length = text.length + readInt();
const letters = [...text];

function main() {
  let best = 0;

  for (let start = 0; start < length; start++) {
    for (let half = 1; start + 2 * half <= length; half++) {
      let isRepeat = true;

      for (
        let place = start;
        place < start + half && place + half < letters.length;
        place++
      ) {
        if (letters[place] !== letters[place + half]) {
          isRepeat = false;
          break;
        }
      }

      if (isRepeat) {
        best = Math.max(best, 2 * half);
      }
    }
  }

  console.log(best);
}

main();
