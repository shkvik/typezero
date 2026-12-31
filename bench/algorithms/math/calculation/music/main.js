import { readTriple } from "../../../shared/shared.js";

const [duration, loaded, rate] = readTriple();

function main() {
  let ready = loaded;
  let starts = 0;

  while (ready < duration) {
    ready *= rate;
    starts++;
  }

  console.log(starts);
}

main();
