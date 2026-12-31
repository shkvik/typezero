import { readText } from "../../../shared/shared.js";

function main() {
  let index = 0;

  for (const digit of readText()) {
    index = index * 2 + (digit === "4" ? 1 : 2);
  }

  console.log(index);
}

main();
