import { readText } from "../../../shared/shared.js";

const kLetters = "abcdefghijklmnopqrstuvwxyz";

function main() {
  let answer = 0;

  for (const letter of readText()) {
    answer += kLetters.toUpperCase().indexOf(letter) + 1;
    answer -= kLetters.indexOf(letter) + 1;
  }

  console.log(answer);
}

main();
