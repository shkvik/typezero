import { readText } from "../../shared/shared.js";

const text = readText();

function main() {
  let best = 0;

  for (let from = 0; from < text.length; from++) {
    for (let to = from + 1; to <= text.length; to++) {
      if (text.indexOf(text.slice(from, to), from + 1) >= 0) {
        best = Math.max(best, to - from);
      }
    }
  }

  console.log(best);
}

main();
