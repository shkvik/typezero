import { readPair } from "../../../shared/shared.js";

function smallest(length, sum) {
  let left = sum;
  let text = "";

  for (let place = 0; place < length; place++) {
    const rest = 9 * (length - place - 1);
    const digit = Math.max(place === 0 && length > 1 ? 1 : 0, left - rest);

    text += String(digit);
    left -= digit;
  }

  return text;
}

function largest(length, sum) {
  let left = sum;
  let text = "";

  for (let place = 0; place < length; place++) {
    const digit = Math.min(9, left);

    text += String(digit);
    left -= digit;
  }

  return text;
}

const [length, sum] = readPair();
const isPossible = sum <= 9 * length && (sum > 0 || length === 1);

if (isPossible) {
  console.log(`${smallest(length, sum)} ${largest(length, sum)}`);
} else {
  console.log("-1 -1");
}
