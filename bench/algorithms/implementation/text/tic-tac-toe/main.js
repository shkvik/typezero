import { readPair, readText } from "../../../shared/shared.js";

function readField() {
  const rows = [];

  while (rows.length < 9) {
    const line = readText().replaceAll(" ", "");

    if (line !== "") {
      rows.push(line.split(""));
    }
  }

  return rows;
}

function marked(field, isWanted) {
  return field.map((line, row) =>
    line.map((cell, column) =>
      cell === "." && isWanted(row, column) ? "!" : cell,
    ),
  );
}

function shown(field) {
  const lines = field.map((line) => {
    const text = line.join("");

    return `${text.slice(0, 3)} ${text.slice(3, 6)} ${text.slice(6)}`;
  });

  return [0, 3, 6]
    .map((start) => lines.slice(start, start + 3).join("\n"))
    .join("\n\n");
}

const field = readField();
const [x, y] = readPair();
const smallRow = (x - 1) % 3;
const smallColumn = (y - 1) % 3;
const near = marked(
  field,
  (row, column) =>
    Math.trunc(row / 3) === smallRow && Math.trunc(column / 3) === smallColumn,
);
const hasPlace = near.some((line) => line.includes("!"));

console.log(shown(hasPlace ? near : marked(field, () => true)));
