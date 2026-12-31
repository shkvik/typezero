import { readInts, readTriple } from "../../../shared/shared.js";

const [tasks, , minutes] = readTriple();
const times = readInts().sort((a, b) => a - b);
const whole = times.reduce((sum, time) => sum + time, 0);

function main() {
  let best = 0;

  for (let done = 0; done <= tasks && done * whole <= minutes; done++) {
    let left = minutes - done * whole;
    let points = done * (times.length + 1);

    for (const time of times) {
      if (time > 0) {
        const count = Math.min(tasks - done, Math.trunc(left / time));

        points += count;
        left -= count * time;
      }
    }

    best = Math.max(best, points);
  }

  console.log(best);
}

main();
