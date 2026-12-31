import { readInts } from "../../shared/shared.js";

const [x1 = 0, y1 = 0, inner1 = 0, outer1 = 0] = readInts();
const [x2 = 0, y2 = 0, inner2 = 0, outer2 = 0] = readInts();
const squared = (x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2);

function isClean(radius, inner, outer) {
  const around = radius - outer;
  const inside = inner - radius;

  return (
    squared >= (radius + outer) * (radius + outer) ||
    (around >= 0 && around * around >= squared) ||
    (inside >= 0 && inside * inside >= squared)
  );
}

const contours = [
  isClean(inner1, inner2, outer2),
  isClean(outer1, inner2, outer2),
  isClean(inner2, inner1, outer1),
  isClean(outer2, inner1, outer1),
];

console.log(contours.filter((isWhole) => isWhole).length);
