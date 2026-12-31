import { readPair, readText } from "../../shared/shared.js";

const [size, count] = readPair();
const text = readText();

function main() {
  let border = size - 1;

  while (border > 0 && text.slice(0, border) !== text.slice(size - border)) {
    border--;
  }

  console.log(`${text}${text.slice(border).repeat(Math.max(0, count - 1))}`);
}

main();
