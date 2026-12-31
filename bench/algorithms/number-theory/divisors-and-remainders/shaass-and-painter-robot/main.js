import { readPair, readWords } from "../../../shared/shared.js";

function turnAtWalls(robot, rows, columns) {
  if (robot.x === 1) {
    robot.dx = 1;
  }
  if (robot.x === rows) {
    robot.dx = -1;
  }
  if (robot.y === 1) {
    robot.dy = 1;
  }
  if (robot.y === columns) {
    robot.dy = -1;
  }
}

function paintUsed(robot, rows, columns) {
  const visited = new Set();
  let paint = 1;

  for (let step = 0; step < 4 * (rows + columns); step++) {
    visited.add(`${robot.x} ${robot.y}`);

    if (visited.size === rows + columns - 2) {
      return paint;
    }

    turnAtWalls(robot, rows, columns);

    const down = robot.dx === 1 ? rows - robot.x : robot.x - 1;
    const right = robot.dy === 1 ? columns - robot.y : robot.y - 1;
    const distance = Math.min(down, right);

    robot.x += robot.dx * distance;
    robot.y += robot.dy * distance;
    paint += distance;
  }

  return -1;
}

const [rows, columns] = readPair();
const [x = "", y = "", direction = ""] = readWords();
const robot = {
  x: Number(x),
  y: Number(y),
  dx: direction.startsWith("U") ? -1 : 1,
  dy: direction.endsWith("L") ? -1 : 1,
};

console.log(paintUsed(robot, rows, columns));
