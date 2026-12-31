import { readWords } from "../../../shared/shared.js";

const cells = readWords().map((name) => ({
  x: "abcdefgh".indexOf(name.slice(0, 1)),
  y: "12345678".indexOf(name.slice(1)),
}));
const kNowhere = { x: -5, y: -5 };
const king = cells[2] ?? kNowhere;
const black = cells[3] ?? kNowhere;
const isSame = (one, other) => one.x === other.x && one.y === other.y;

function isHit(rook, goal) {
  if (isSame(rook, goal) || (rook.x !== goal.x && rook.y !== goal.y)) {
    return false;
  }

  const stepX = Math.sign(goal.x - rook.x);
  const stepY = Math.sign(goal.y - rook.y);
  let x = rook.x + stepX;
  let y = rook.y + stepY;

  while (x !== goal.x || y !== goal.y) {
    const isKing = king.x === x && king.y === y;

    if (
      isKing ||
      cells.slice(0, 2).some((cell) => cell.x === x && cell.y === y)
    ) {
      return false;
    }

    x += stepX;
    y += stepY;
  }

  return true;
}

function isBeaten(goal) {
  const isNear =
    Math.abs(goal.x - king.x) <= 1 && Math.abs(goal.y - king.y) <= 1;

  return isNear || cells.slice(0, 2).some((rook) => isHit(rook, goal));
}

function main() {
  let isMate = true;

  for (let stepX = -1; stepX <= 1; stepX++) {
    for (let stepY = -1; stepY <= 1; stepY++) {
      const goal = { x: black.x + stepX, y: black.y + stepY };
      const isInside = goal.x >= 0 && goal.x < 8 && goal.y >= 0 && goal.y < 8;

      if (isInside && !isBeaten(goal)) {
        isMate = false;
      }
    }
  }

  console.log(isMate ? "CHECKMATE" : "OTHER");
}

main();
