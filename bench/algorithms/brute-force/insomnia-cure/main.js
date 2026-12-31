import { readInt } from "../../shared/shared.js";

const steps = [readInt(), readInt(), readInt(), readInt()];
const dragons = readInt();

function main() {
  let damaged = 0;

  for (let dragon = 1; dragon <= dragons; dragon++) {
    if (steps.some((step) => step > 0 && dragon % step === 0)) {
      damaged++;
    }
  }

  console.log(damaged);
}

main();
