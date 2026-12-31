import { readPair, readTriple } from "../../../shared/shared.js";

const [end, from, to] = readTriple();
const [tramPace, ownPace] = readPair();
const [start, side] = readPair();
const wanted = to > from ? 1 : -1;

function main() {
  let place = start;
  let step = side;
  let meters = 0;

  while (place !== from || step !== wanted) {
    if (place + step < 0 || place + step > end) {
      step = -step;

      if (place === from && step === wanted) {
        break;
      }
    }

    place += step;
    meters++;
  }

  const distance = Math.abs(from - to);

  console.log(Math.min(distance * ownPace, (meters + distance) * tramPace));
}

main();
