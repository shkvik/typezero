import { readInts } from "../../../shared/shared.js";

const [factor = 1, extra = 0, seconds = 0, start = 1] = readInts();

function main() {
  let bacteria = 1;
  let skipped = 0;

  while (skipped < seconds && bacteria * factor + extra <= start) {
    bacteria = bacteria * factor + extra;
    skipped++;
  }

  console.log(seconds - skipped);
}

main();
