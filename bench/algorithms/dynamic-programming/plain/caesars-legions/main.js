import { multiply, readInts } from "../../../shared/shared.js";

const kModulo = 100000000;
const [footmen = 0, horsemen = 0, most1 = 0, most2 = 0] = readInts();
const width = horsemen + 1;
const lastFoot = new Array((footmen + 1) * width).fill(0);
const lastHorse = new Array((footmen + 1) * width).fill(0);

lastFoot[0] = 1;
lastHorse[0] = 1;

for (let foot = 0; foot <= footmen; foot++) {
  for (let horse = 0; horse <= horsemen; horse++) {
    if (foot + horse === 0) {
      continue;
    }

    let first = 0;
    let second = 0;

    for (let run = 1; run <= Math.min(most1, foot); run++) {
      first += lastHorse[multiply(foot - run, width, kModulo) + horse];
    }

    for (let run = 1; run <= Math.min(most2, horse); run++) {
      second += lastFoot[multiply(foot, width, kModulo) + horse - run];
    }

    lastFoot[foot * width + horse] = first % kModulo;
    lastHorse[foot * width + horse] = second % kModulo;
  }
}

const cell = footmen * width + horsemen;

console.log((lastFoot[cell] + lastHorse[cell]) % kModulo);
