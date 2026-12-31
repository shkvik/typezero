import { readText } from "../../../shared/shared.js";

const letters = [...readText()];

function main() {
  let last = -1;
  let jump = 0;

  for (const [index, letter] of letters.entries()) {
    if ("AEIOUY".includes(letter)) {
      jump = Math.max(jump, index - last);
      last = index;
    }
  }

  console.log(Math.max(jump, letters.length - last));
}

main();
