import { readInt, readText } from "../../../shared/shared.js";

const size = readInt();

function read() {
  const rows = [];

  for (let row = 0; row < size; row++) {
    rows.push(readText());
  }

  return rows;
}

function turned(map) {
  return map.map((_, column) => {
    let line = "";

    for (let row = size - 1; row >= 0; row--) {
      line += map[row]?.[column] ?? "";
    }

    return line;
  });
}

function main() {
  let first = read();
  const second = read();
  const flipped = second.slice();
  const wanted = second.join(" ");

  flipped.reverse();

  const other = flipped.join(" ");
  let same = false;

  for (let turn = 0; turn < 4; turn++) {
    const own = first.join(" ");

    same = same || own === wanted || own === other;
    first = turned(first);
  }

  console.log(same ? "Yes" : "No");
}

main();
