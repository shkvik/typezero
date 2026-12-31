import { readInts, readPair } from "../../shared/shared.js";

const kNear = 0.00000001;
const pointOf = (x, y) => ({
  x: x,
  y: y,
});
const [xv, yv] = readPair();
const [xp, yp] = readPair();
const readLineOf = () => {
  const [x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();

  return { from: pointOf(x1, y1), to: pointOf(x2, y2) };
};
const wall = readLineOf();
const mirror = readLineOf();

function side(from, to, point) {
  const value =
    (to.x - from.x) * (point.y - from.y) - (to.y - from.y) * (point.x - from.x);

  return Math.abs(value) < kNear ? 0 : value > 0.0 ? 1 : -1;
}

function isBetween(value, one, other) {
  return (
    value >= Math.min(one, other) - kNear &&
    value <= Math.max(one, other) + kNear
  );
}

function isCrossed(from, to, line) {
  const first = side(from, to, line.from);
  const second = side(from, to, line.to);
  const third = side(line.from, line.to, from);
  const fourth = side(line.from, line.to, to);

  if (first === 0 && second === 0) {
    return (
      (isBetween(line.from.x, from.x, to.x) &&
        isBetween(line.from.y, from.y, to.y)) ||
      (isBetween(line.to.x, from.x, to.x) &&
        isBetween(line.to.y, from.y, to.y)) ||
      (isBetween(from.x, line.from.x, line.to.x) &&
        isBetween(from.y, line.from.y, line.to.y))
    );
  }

  return first * second <= 0 && third * fourth <= 0;
}

function canSee() {
  const victor = pointOf(xv, yv);
  const peter = pointOf(xp, yp);
  const first = side(mirror.from, mirror.to, victor);
  const second = side(mirror.from, mirror.to, peter);

  if (!isCrossed(victor, peter, wall)) {
    const isOnLine = first === 0 && second === 0;

    if (isOnLine || !isCrossed(victor, peter, mirror)) {
      return true;
    }
  }

  if (first === 0 || first !== second) {
    return false;
  }

  const wide = mirror.to.x - mirror.from.x;
  const high = mirror.to.y - mirror.from.y;
  const length = wide * wide + high * high;
  const along = (point) =>
    ((point.x - mirror.from.x) * wide + (point.y - mirror.from.y) * high) /
    length;
  const aside = (point) =>
    Math.abs(
      (point.y - mirror.from.y) * wide - (point.x - mirror.from.x) * high,
    );
  const own = aside(victor);
  const other = aside(peter);
  const place = (along(victor) * other + along(peter) * own) / (own + other);

  if (place < -kNear || place > 1.0 + kNear) {
    return false;
  }

  const middle = {
    x: mirror.from.x + wide * place,
    y: mirror.from.y + high * place,
  };

  return !isCrossed(victor, middle, wall) && !isCrossed(peter, middle, wall);
}

console.log(canSee() ? "YES" : "NO");
