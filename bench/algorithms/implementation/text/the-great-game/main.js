import { readText } from "../../../shared/shared.js";

const kBeats = { "[]": "()", "()": "8<", "8<": "[]" };

function moves(text) {
  const found = [];

  for (let place = 0; place < text.length; place += 2) {
    found.push(text.slice(place, place + 2));
  }

  return found;
}

const first = moves(readText());
const second = moves(readText());
const score = first.reduce((sum, move, index) => {
  const other = second[index] ?? "";

  if (kBeats[move] === other) {
    return sum + 1;
  }

  return kBeats[other] === move ? sum - 1 : sum;
}, 0);

if (score === 0) {
  console.log("TIE");
} else {
  console.log(`TEAM ${score > 0 ? 1 : 2} WINS`);
}
