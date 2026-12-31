import { readText } from "../../shared/shared.js";

const letters = [...readText()];

function main() {
  let different = 0;

  for (let index = 0; index < Math.trunc(letters.length / 2); index++) {
    if (letters[index] !== letters[letters.length - 1 - index]) {
      different++;
    }
  }

  const isOdd = letters.length % 2 === 1;

  console.log(different === 1 || (different === 0 && isOdd) ? "YES" : "NO");
}

main();
