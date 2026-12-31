import { readInt, readText } from "../../shared/shared.js";

readInt();

const level = readText();

function main() {
  let isGood = false;

  for (let start = 0; start < level.length; start++) {
    for (let step = 1; start + 4 * step < level.length; step++) {
      isGood ||= [0, 1, 2, 3, 4].every(
        (index) => level.at(start + index * step) === "*",
      );
    }
  }

  console.log(isGood ? "yes" : "no");
}

main();
