import { readInt, readText } from "../../../shared/shared.js";

readInt();

const brackets = [...readText()];
const marks = [];

function main() {
  let level = 0;
  let deepest = 0;

  for (const bracket of brackets) {
    level += bracket === "[" ? 1 : -1;
    deepest = Math.max(deepest, level);
  }

  const last = 2 * deepest;
  let column = 0;

  level = 0;

  for (const [index, bracket] of brackets.entries()) {
    const isOpen = bracket === "[";

    if (!isOpen) {
      level--;
    }

    const top = level;
    const bottom = last - level;

    for (let row = top; row <= bottom; row++) {
      const isEdge = row === top || row === bottom;

      marks.push({ row, column, sign: isEdge ? "+" : "|" });

      if (isEdge) {
        const side = isOpen ? column + 1 : column - 1;

        marks.push({ row, column: side, sign: "-" });
      }
    }

    if (isOpen) {
      level++;
    }

    column += isOpen && brackets[index + 1] === "]" ? 4 : 1;
  }

  for (let row = 0; row <= last; row++) {
    const line = [];
    const own = marks.filter((mark) => mark.row === row);

    for (let place = 0; place < column; place++) {
      line.push(own.find((mark) => mark.column === place)?.sign ?? " ");
    }

    console.log(line.join(""));
  }
}

main();
