import { readBigPair } from "../../../shared/shared.js";

const [from, to] = readBigPair();

function upTo(most) {
  if (most < 10n) {
    return most;
  }

  let first = most;

  while (first >= 10n) {
    first /= 10n;
  }

  return most / 10n + 9n - (first > most % 10n ? 1n : 0n);
}

console.log(String(upTo(to) - upTo(from - 1n)));
