import { readInts } from "../../../shared/shared.js";

const [end = 1, tank = 1, station = 1, journeys = 1] = readInts();

function refuels() {
  let left = tank - station;
  let count = 0;

  if (left < 0) {
    return -1;
  }

  for (let journey = 1; journey <= journeys; journey++) {
    const ahead = journey % 2 === 1 ? end - station : station;
    const needed = journey === journeys ? ahead : 2 * ahead;

    if (left < needed) {
      left = tank;
      count++;
    }

    if (left < needed) {
      return -1;
    }

    left -= needed;
  }

  return count;
}

console.log(refuels());
