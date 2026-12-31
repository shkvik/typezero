import { readInts } from "../../shared/shared.js";

const points = readInts();

function isRight(place) {
  const [x1 = 0, y1 = 0, x2 = 0, y2 = 0, x3 = 0, y3 = 0] = place;
  const squared = (x, y) => x * x + y * y;
  const [a = 0, b = 0, c = 0] = [
    squared(x1 - x2, y1 - y2),
    squared(x2 - x3, y2 - y3),
    squared(x1 - x3, y1 - y3),
  ].sort((one, other) => one - other);

  return a > 0 && a + b === c;
}

function isAlmost() {
  for (let index = 0; index < 6; index++) {
    for (const step of [1, -1]) {
      const moved = points.slice();

      moved[index] += step;

      if (isRight(moved)) {
        return true;
      }
    }
  }

  return false;
}

if (isRight(points)) {
  console.log("RIGHT");
} else {
  console.log(isAlmost() ? "ALMOST" : "NEITHER");
}
