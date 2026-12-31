import { readInt } from "../../shared/shared.js";

function digitAt(position) {
  let place = position - 1;
  let digits = 1;
  let first = 1;

  while (place >= first * 9 * digits) {
    place -= first * 9 * digits;
    first *= 10;
    digits++;
  }

  const number = first + Math.trunc(place / digits);

  return String(number).charAt(place % digits);
}

console.log(digitAt(readInt()));
