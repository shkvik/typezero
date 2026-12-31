import { readInts } from "../../shared/shared.js";

function readSheet() {
  const [x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();

  return { x1, y1, x2, y2 };
}

function common(one, other) {
  return {
    x1: Math.max(one.x1, other.x1),
    y1: Math.max(one.y1, other.y1),
    x2: Math.min(one.x2, other.x2),
    y2: Math.min(one.y2, other.y2),
  };
}

function area(sheet) {
  return Math.max(0, sheet.x2 - sheet.x1) * Math.max(0, sheet.y2 - sheet.y1);
}

const white = readSheet();
const first = common(white, readSheet());
const second = common(white, readSheet());
const hidden = area(first) + area(second) - area(common(first, second));

console.log(area(white) > hidden ? "YES" : "NO");
