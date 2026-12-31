import { readInt, readInts } from "../../../shared/shared.js";

readInt();

function main() {
  let last = 0;

  for (const minute of [...readInts(), 91]) {
    if (minute - last > 15) {
      break;
    }

    last = minute;
  }

  console.log(Math.min(90, last + 15));
}

main();
