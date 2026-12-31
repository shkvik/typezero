import { readText } from "../../../shared/shared.js";

readText();

function main() {
  let result = "";
  let vowel = false;

  for (const letter of readText()) {
    const own = "aeiouy".includes(letter);

    if (!own || !vowel) {
      result += letter;
    }

    vowel = own;
  }

  console.log(result);
}

main();
