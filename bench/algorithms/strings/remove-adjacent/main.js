import { readInt, readText } from "../../shared/shared.js";

readInt();

const letters = [...readText()].map((letter) =>
  "abcdefghijklmnopqrstuvwxyz".indexOf(letter),
);

function main() {
  let removed = 0;

  for (let letter = 25; letter >= 1; letter--) {
    while (true) {
      const place = letters.findIndex(
        (own, index) =>
          own === letter &&
          (letters[index - 1] === letter - 1 ||
            letters[index + 1] === letter - 1),
      );

      if (place < 0) {
        break;
      }

      letters.splice(place, 1);
      removed++;
    }
  }

  console.log(removed);
}

main();
