import { readPair } from "../../shared/shared.js";

function valueAt(place) {
  return place % 2 === 1 ? 1 : 1 + valueAt(Math.trunc(place / 2));
}

const [, place] = readPair();

console.log(valueAt(place));
