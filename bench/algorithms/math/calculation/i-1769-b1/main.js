import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const files = readInts();
const total = files.reduce((sum, file) => sum + file, 0);
const seen = new Array(101).fill(0);

function main() {
  let copied = 0;

  seen[0] = 1;

  for (const file of files) {
    for (let own = 1; own <= file; own++) {
      copied++;

      if (file > 0 && total > 0) {
        const first = Math.trunc((100 * own) / file);

        if (first === Math.trunc((100 * copied) / total)) {
          seen[first] = 1;
        }
      }
    }
  }

  for (const [percent, mark] of seen.entries()) {
    if (mark === 1) {
      console.log(percent);
    }
  }
}

main();
