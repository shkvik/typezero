import { readInts, readPair } from "../../../shared/shared.js";

const [cups, pages] = readPair();
const dosages = readInts().sort((a, b) => b - a);

function main() {
  let best = -1;

  for (let days = cups; days >= 1; days--) {
    const written = dosages.reduce(
      (sum, dosage, index) =>
        sum + Math.max(0, dosage - Math.trunc(index / days)),
      0,
    );

    if (written >= pages) {
      best = days;
    }
  }

  console.log(best);
}

main();
