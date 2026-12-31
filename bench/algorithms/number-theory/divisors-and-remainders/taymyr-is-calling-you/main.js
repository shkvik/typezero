import { readTriple } from "../../../shared/shared.js";

const [calls, artists, day] = readTriple();

function main() {
  let killed = 0;

  for (let minute = 1; minute <= day; minute++) {
    if (calls > 0 && artists > 0) {
      if (minute % calls === 0 && minute % artists === 0) {
        killed++;
      }
    }
  }

  console.log(killed);
}

main();
