import { readInts, readTriple } from "../../shared/shared.js";

const [count, , color] = readTriple();
const balls = readInts();

function destroyed(place) {
  const row = [...balls.slice(0, place), color, ...balls.slice(place)];
  let changed = true;

  while (changed) {
    changed = false;

    for (let from = 0; from < row.length; from++) {
      let to = from;

      while (to < row.length && row[to] === row[from]) {
        to++;
      }

      if (to - from >= 3) {
        row.splice(from, to - from);
        changed = true;
        break;
      }
    }
  }

  return Math.max(0, count - row.length);
}

function main() {
  let most = 0;

  for (let place = 0; place <= count; place++) {
    most = Math.max(most, destroyed(place));
  }

  console.log(most);
}

main();
