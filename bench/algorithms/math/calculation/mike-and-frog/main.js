import { multiply, readInt, readPair } from "../../../shared/shared.js";

const modulo = Math.max(1, readInt());
const xaniar = readPair();
const xaniarStep = readPair();
const abol = readPair();
const abolStep = readPair();

function reach(from, to, step) {
  let height = from;

  for (let time = 1; time <= modulo; time++) {
    height = (multiply(height, step[0], modulo) + step[1]) % modulo;

    if (height === to) {
      return time;
    }
  }

  return 0;
}

function answer() {
  const first = reach(xaniar[0], xaniar[1], xaniarStep);
  const second = reach(abol[0], abol[1], abolStep);

  if (first === 0 || second === 0) {
    return -1;
  }

  if (first === second) {
    return first;
  }

  const firstCycle = reach(xaniar[1], xaniar[1], xaniarStep);
  const secondCycle = reach(abol[1], abol[1], abolStep);
  const rounds = firstCycle === 0 ? 0 : 2 * modulo;

  for (let round = 0; round <= rounds; round++) {
    const time = first + round * firstCycle;
    const later = time - second;

    if (later === 0) {
      return time;
    }

    if (later > 0 && secondCycle > 0 && later % secondCycle === 0) {
      return time;
    }
  }

  return -1;
}

console.log(answer());
