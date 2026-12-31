import { readInt, readInts } from "../../../shared/shared.js";

const people = readInt();
const crushes = readInts();

function gcd(first, second) {
  return second === 0 ? first : gcd(second, first % second);
}

function roundFrom(start) {
  let person = start;

  for (let calls = 1; calls <= people; calls++) {
    person = (crushes[person] ?? 1) - 1;

    if (person === start) {
      return calls % 2 === 0 ? Math.trunc(calls / 2) : calls;
    }
  }

  return undefined;
}

function smallestTime() {
  let time = 1;

  for (let person = 0; person < people; person++) {
    const round = roundFrom(person);
    if (round === undefined) {
      return -1;
    }

    const common = gcd(time, round);

    time = common === 0 ? time : Math.trunc(time / common) * round;
  }

  return time;
}

console.log(smallestTime());
