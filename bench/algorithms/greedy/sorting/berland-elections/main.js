import { readInts } from "../../../shared/shared.js";

const [count = 0, seats = 0, citizens = 0, voted = 0] = readInts();
const votes = new Array(count).fill(0);
const times = new Array(count).fill(0);

for (const [time, candidate] of readInts().entries()) {
  votes[candidate - 1] += 1;
  times[candidate - 1] = time;
}

const left = citizens - voted;

function outcome(own) {
  const most = votes[own] + left;
  const isAbove = (other) =>
    votes[other] > most ||
    (votes[other] === most && (left > 0 || times[other] < times[own]));
  const others = votes
    .map((_, index) => index)
    .filter((index) => index !== own);

  if (most === 0 || others.filter((other) => isAbove(other)).length >= seats) {
    return 3;
  }

  if (votes[own] === 0) {
    return 2;
  }

  const needs = others.map((other) => {
    const gap = votes[own] - votes[other];
    const isAhead = gap < 0 || (gap === 0 && times[other] < times[own]);

    return isAhead ? 0 : gap + 1;
  });
  let rest = left;
  let above = 0;

  needs.sort((a, b) => a - b);

  for (const need of needs) {
    if (need > rest) {
      break;
    }

    rest -= need;
    above++;
  }

  return above >= seats ? 2 : 1;
}

console.log(votes.map((_, index) => outcome(index)).join(" "));
