import { readPair } from "../../shared/shared.js";

const points = [];

for (let index = 0; index < 3; index++) {
  const [x, y] = readPair();

  points.push({ x, y });
}

const isOutside = (value, one, other) =>
  value <= Math.min(one, other) || value >= Math.max(one, other);

function segments() {
  const [a] = points;

  if (
    points.every((point) => point.x === a?.x) ||
    points.every((point) => point.y === a?.y)
  ) {
    return 1;
  }

  for (const [i, one] of points.entries()) {
    for (const [j, other] of points.entries()) {
      const third = points[3 - i - j];

      if (i === j || third === undefined) {
        continue;
      }

      if (
        (one.x === other.x && isOutside(third.y, one.y, other.y)) ||
        (one.y === other.y && isOutside(third.x, one.x, other.x))
      ) {
        return 2;
      }
    }
  }

  return 3;
}

console.log(segments());
