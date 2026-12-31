import { readText } from "../../shared/shared.js";

const heading = readText();
const text = readText();
const letters = new Map();

for (const letter of heading) {
  letters.set(letter, (letters.get(letter) ?? 0) + 1);
}

function main() {
  let possible = true;

  for (const letter of text) {
    const left = letters.get(letter) ?? 0;

    if (letter !== " ") {
      possible = possible && left > 0;
      letters.set(letter, left - 1);
    }
  }

  console.log(possible ? "YES" : "NO");
}

main();
