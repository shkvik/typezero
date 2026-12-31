import { readInt, readText } from "../../../shared/shared.js";

const commands = readText();
const changes = readInt();
const known = new Map();

function farthest(index, left, direction) {
  if (left < 0) {
    return -1000;
  }
  if (index === commands.length) {
    return left % 2 === 0 ? 0 : -1000;
  }

  const key = `${index} ${left} ${direction}`;
  const saved = known.get(key);
  if (saved !== undefined) {
    return saved;
  }

  const isForward = commands[index] === "F";
  const walk =
    direction + farthest(index + 1, isForward ? left : left - 1, direction);
  const turn = farthest(index + 1, isForward ? left - 1 : left, -direction);
  const best = Math.max(walk, turn);

  known.set(key, best);

  return best;
}

console.log(Math.max(farthest(0, changes, 1), farthest(0, changes, -1)));
