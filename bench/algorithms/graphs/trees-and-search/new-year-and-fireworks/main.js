import { readInt, readInts } from "../../../shared/shared.js";

const kWidth = 320;
const kStepsX = [0, 1, 1, 1, 0, -1, -1, -1];
const kStepsY = [1, 1, 0, -1, -1, -1, 0, 1];

readInt();

const visited = new Set();

function main() {
  let parts = new Set([(160 * kWidth + 160) << 3]);

  for (const time of readInts()) {
    const next = new Set();

    for (const part of parts) {
      const direction = part & 7;
      const step = kStepsX[direction] * kWidth + kStepsY[direction];
      let place = part >> 3;

      for (let cell = 0; cell < time; cell++) {
        visited.add(place);
        place += step;
      }

      const last = place - step;

      for (const turned of [(direction + 1) & 7, (direction + 7) & 7]) {
        const move = kStepsX[turned] * kWidth + kStepsY[turned];

        next.add(((last + move) << 3) | turned);
      }
    }

    parts = next;
  }

  console.log(visited.size);
}

main();
