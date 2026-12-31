import { readPair } from "../../../shared/shared.js";

const kNever = 9000000000000000000;

function readLaser() {
  const [power, reload] = readPair();

  return { power, reload };
}

function fastest(lasers, health, shield) {
  const best = new Array(health + 1).fill(kNever);
  let answer = kNever;

  best[0] = 0;

  for (let damage = 0; damage < health; damage++) {
    const start = best[damage];
    if (start === kNever) {
      continue;
    }

    for (const [index, laser] of lasers.entries()) {
      const other = lasers[1 - index] ?? laser;
      if (other.reload <= 0) {
        continue;
      }

      for (let shots = 1; shots <= health - damage; shots++) {
        const time = shots * laser.reload;
        const others = Math.min(health, Math.trunc(time / other.reload));
        const single =
          damage +
          shots * (laser.power - shield) +
          others * (other.power - shield);

        if (single >= health) {
          answer = Math.min(answer, start + time);
        }
        if (others > 0) {
          const together = Math.min(health, single + shield);

          best[together] = Math.min(best[together], start + time);
        }
        if (single >= health) {
          break;
        }
      }
    }
  }

  return Math.min(answer, best[health]);
}

const lasers = [readLaser(), readLaser()];
const [health, shield] = readPair();

console.log(fastest(lasers, health, shield));
