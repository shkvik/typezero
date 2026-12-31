import { readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;

function cycles(length) {
  let home = 1;
  let away = 0;

  for (let step = 0; step < length; step++) {
    [home, away] = [(3 * away) % kModulo, (home + 2 * away) % kModulo];
  }

  return home;
}

console.log(cycles(readInt()));
