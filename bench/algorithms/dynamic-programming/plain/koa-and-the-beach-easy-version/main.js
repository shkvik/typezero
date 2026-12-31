import { readInt, readInts, readTriple } from "../../../shared/shared.js";

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const [length, tide, most] = readTriple();
  const depths = readInts();
  const period = 2 * tide;
  let isDry = new Array(period).fill(1);

  for (const depth of depths) {
    const next = new Array(period).fill(0);

    for (let round = 0; round < 2 * period; round++) {
      const time = round % Math.max(1, period);
      const before = (time + period - 1) % Math.max(1, period);
      const extra = time <= tide ? time : period - time;

      if (depth + extra <= most) {
        if (isDry[before] === 1 || next[before] === 1) {
          next[time] = 1;
        }
      }
    }

    isDry = next;
  }

  console.log(length > 0 && isDry.includes(1) ? "Yes" : "No");
}
