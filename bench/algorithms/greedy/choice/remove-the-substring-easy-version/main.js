import { readText } from "../../../shared/shared.js";

const text = readText();
const part = readText();
const starts = [];
const ends = [];

function main() {
  let place = 0;

  for (const letter of part) {
    place = text.indexOf(letter, place) + 1;
    starts.push(place);
  }

  place = text.length;

  for (const letter of [...part].reverse()) {
    place = text.slice(0, place).lastIndexOf(letter);
    ends.push(place);
  }

  ends.reverse();

  let best = Math.max(ends[0], text.length - starts[starts.length - 1]);

  for (let index = 0; index + 1 < part.length; index++) {
    best = Math.max(best, ends[index + 1] - starts[index]);
  }

  console.log(best);
}

main();
