import { readPair } from "../../../shared/shared.js";

const [hours, minutes] = readPair();

function places(most) {
  let count = 1;

  for (let left = Math.trunc(most / 7); left > 0; left = Math.trunc(left / 7)) {
    count++;
  }

  return count;
}

const hourPlaces = places(hours - 1);
const minutePlaces = places(minutes - 1);

function count(place, used, hour, minute) {
  if (place === hourPlaces + minutePlaces) {
    return hour < hours && minute < minutes ? 1 : 0;
  }

  let total = 0;

  for (let digit = 0; digit < 7; digit++) {
    const own = 1 << digit;

    if ((used & own) === 0) {
      const early = place < hourPlaces;
      const nextHour = early ? hour * 7 + digit : hour;
      const nextMinute = early ? minute : minute * 7 + digit;

      total += count(place + 1, used | own, nextHour, nextMinute);
    }
  }

  return total;
}

console.log(hourPlaces + minutePlaces > 7 ? 0 : count(0, 0, 0, 0));
