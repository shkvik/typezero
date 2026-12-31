import { readText } from "../../../shared/shared.js";

const hint = readText();
const letters = new Set();

function main() {
  let codes = 1;

  for (const [index, symbol] of [...hint].entries()) {
    if (symbol === "?") {
      codes *= index === 0 ? 9 : 10;
    } else if (symbol >= "A" && symbol <= "J" && !letters.has(symbol)) {
      codes *= index === 0 ? 9 : 10 - letters.size;
      letters.add(symbol);
    }
  }

  console.log(codes);
}

main();
