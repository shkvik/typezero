import { readInts, readPair } from "../../../shared/shared.js";

const [, length] = readPair();

function main() {
  let best = length;

  for (const bucket of readInts()) {
    if (bucket > 0 && length % bucket === 0) {
      best = Math.min(best, Math.trunc(length / bucket));
    }
  }

  console.log(best);
}

main();
