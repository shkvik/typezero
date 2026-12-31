import { readText } from "../../shared/shared.js";

readText();

function main() {
  let most = 0;
  let letters = new Set();

  for (const letter of readText()) {
    if (letter >= "a" && letter <= "z") {
      letters.add(letter);
    } else {
      letters = new Set();
    }

    most = Math.max(most, letters.size);
  }

  console.log(most);
}

main();
