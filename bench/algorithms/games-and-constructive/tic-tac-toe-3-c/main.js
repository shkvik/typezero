import { readText } from "../../shared/shared.js";

const grid = `${readText()}${readText()}${readText()}`;
const kLines = [
  [0, 1, 2],
  [3, 4, 5],
  [6, 7, 8],
  [0, 3, 6],
  [1, 4, 7],
  [2, 5, 8],
  [0, 4, 8],
  [2, 4, 6],
];
const amount = (mark) => [...grid].filter((cell) => cell === mark).length;
const hasLine = (mark) =>
  kLines.some((line) => line.every((place) => grid.at(place) === mark));

function verdict() {
  const crosses = amount("X");
  const noughts = amount("0");
  const isFirst = hasLine("X");
  const isSecond = hasLine("0");
  const lead = crosses - noughts;

  if (
    lead < 0 ||
    lead > 1 ||
    (isFirst && isSecond) ||
    (isFirst && lead === 0) ||
    (isSecond && lead === 1)
  ) {
    return "illegal";
  }

  if (isFirst) {
    return "the first player won";
  }

  if (isSecond) {
    return "the second player won";
  }

  if (crosses + noughts === 9) {
    return "draw";
  }

  return lead === 0 ? "first" : "second";
}

console.log(verdict());
