import { readInt, readText } from "../../shared/shared.js";

const kLetters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

readInt();

const letters = [...readText()].map((letter) => kLetters.indexOf(letter));
const genome = [..."ACTG"].map((letter) => kLetters.indexOf(letter));

function main() {
  let best = 1000;

  for (let start = 0; start + 4 <= letters.length; start++) {
    let steps = 0;

    for (const [index, wanted] of genome.entries()) {
      const distance = Math.abs(letters[start + index] - wanted);

      steps += Math.min(distance, 26 - distance);
    }

    best = Math.min(best, steps);
  }

  console.log(best);
}

main();
