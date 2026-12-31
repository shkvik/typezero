import { readText } from "../../shared/shared.js";

function main() {
  let next = 0;
  let isPossible = true;

  for (const letter of readText()) {
    const place = "abcdefghijklmnopqrstuvwxyz".indexOf(letter);

    if (place > next) {
      isPossible = false;
    } else if (place === next) {
      next++;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
