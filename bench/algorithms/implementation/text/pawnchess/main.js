import { readText } from "../../../shared/shared.js";

const rows = [0, 1, 2, 3, 4, 5, 6, 7].map(() => readText());

function main() {
  let white = 8;
  let black = 8;

  for (let column = 0; column < 8; column++) {
    const line = rows.map((row) => row[column] ?? ".");
    const first = line.findIndex((cell) => cell !== ".");
    const last = line.findLastIndex((cell) => cell !== ".");

    if (first >= 0 && line[first] === "W") {
      white = Math.min(white, first);
    }

    if (last >= 0 && line[last] === "B") {
      black = Math.min(black, 7 - last);
    }
  }

  console.log(white <= black ? "A" : "B");
}

main();
