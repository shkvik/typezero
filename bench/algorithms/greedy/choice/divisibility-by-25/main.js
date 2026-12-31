import { readText } from "../../../shared/shared.js";

function movesFor(text, ending) {
  const digits = text.split("");
  let moves = 0;

  for (let index = 1; index >= 0; index--) {
    const place = digits.length - 2 + index;
    const from = digits.slice(0, place + 1).lastIndexOf(ending[index]);

    if (from === -1) {
      return Infinity;
    }

    digits.splice(from, 1);
    digits.splice(place, 0, ending[index]);
    moves += place - from;
  }

  const lead = digits.findIndex((digit) => digit !== "0");

  if (lead === -1) {
    return Infinity;
  }

  const [first] = digits.splice(lead, 1);

  digits.unshift(first);

  return digits.join("").endsWith(ending) ? moves + lead : Infinity;
}

const text = readText();
const best = Math.min(...["00", "25", "50", "75"].map((ending) => movesFor(text, ending)));

console.log(best === Infinity ? -1 : best);
