import { readPair } from "../../../shared/shared.js";

const [stations, red] = readPair();
const [start, rides] = readPair();

function ride(station, length) {
  if (stations <= 0) {
    return 0;
  }

  const step = length % stations;

  return station < red
    ? (station + step) % stations
    : (station - step + stations) % stations;
}

function last() {
  if (stations <= 0) {
    return 0;
  }

  let station = start - 1;
  let left = rides;

  while (left % stations !== 0) {
    station = ride(station, left);
    left--;
  }

  const seen = new Array(stations).fill(-1);
  let blocks = Math.trunc(left / stations);

  while (blocks > 0) {
    if (seen[station] >= 0) {
      const cycle = seen[station] - blocks;

      if (cycle > 0) {
        blocks %= cycle;
      }

      seen.fill(-1);

      if (blocks === 0) {
        break;
      }
    }

    seen[station] = blocks;

    for (let length = stations; length > 0; length--) {
      station = ride(station, length);
    }

    blocks--;
  }

  return station + 1;
}

console.log(last());
