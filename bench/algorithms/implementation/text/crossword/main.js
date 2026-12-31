import { readText } from "../../../shared/shared.js";

const words = [
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
];
const found = [];

function crossword(order) {
  const [top = "", left = "", middle = "", center = "", right = "", low = ""] =
    order.map((index) => words[index] ?? "");
  const row = left.length - 1;
  const column = top.length - 1;

  if (
    middle.length !== top.length + low.length - 1 ||
    center.length !== left.length + right.length - 1 ||
    top.at(0) !== left.at(0) ||
    top.at(-1) !== center.at(0) ||
    left.at(-1) !== middle.at(0) ||
    middle.at(column) !== center.at(row) ||
    middle.at(-1) !== right.at(0) ||
    center.at(-1) !== low.at(0) ||
    low.at(-1) !== right.at(-1)
  ) {
    return undefined;
  }

  const lines = [];

  for (let place = 0; place < center.length; place++) {
    const cells = [];

    for (let index = 0; index < middle.length; index++) {
      if (place === 0 && index <= column) {
        cells.push(top.at(index) ?? "");
      } else if (place === row) {
        cells.push(middle.at(index) ?? "");
      } else if (place === center.length - 1 && index >= column) {
        cells.push(low.at(index - column) ?? "");
      } else if (index === 0 && place < row) {
        cells.push(left.at(place) ?? "");
      } else if (index === column) {
        cells.push(center.at(place) ?? "");
      } else if (index === middle.length - 1 && place > row) {
        cells.push(right.at(place - row) ?? "");
      } else {
        cells.push(".");
      }
    }

    lines.push(cells.join(""));
  }

  return lines.join("\n");
}

function arrange(order) {
  if (order.length === 6) {
    const text = crossword(order);

    if (text !== undefined) {
      found.push(text);
    }

    return;
  }

  for (let index = 0; index < 6; index++) {
    if (!order.includes(index)) {
      arrange([...order, index]);
    }
  }
}

arrange([]);
console.log(found.sort()[0] ?? "Impossible");
