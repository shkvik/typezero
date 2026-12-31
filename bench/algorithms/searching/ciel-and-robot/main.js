import { readPair, readText } from "../../shared/shared.js";

const [x, y] = readPair();
const path = [{ x: 0, y: 0 }];

for (const command of readText()) {
  const last = path.at(-1) ?? { x: 0, y: 0 };

  switch (command) {
    case "U":
      path.push({ x: last.x, y: last.y + 1 });
      break;
    case "D":
      path.push({ x: last.x, y: last.y - 1 });
      break;
    case "L":
      path.push({ x: last.x - 1, y: last.y });
      break;
    default:
      path.push({ x: last.x + 1, y: last.y });
  }
}

const whole = path.at(-1) ?? { x: 0, y: 0 };

function isReached(from) {
  const dx = x - from.x;
  const dy = y - from.y;

  if (dx === 0 && dy === 0) {
    return true;
  }

  const times =
    whole.x !== 0
      ? Math.trunc(dx / whole.x)
      : whole.y !== 0
        ? Math.trunc(dy / whole.y)
        : 0;

  return times >= 0 && times * whole.x === dx && times * whole.y === dy;
}

console.log(path.some((point) => isReached(point)) ? "Yes" : "No");
