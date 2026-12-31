import { readInt, readText } from "../../../shared/shared.js";

readInt();

function main() {
  let stones = 0;

  for (const sign of readText()) {
    stones = sign === "+" ? stones + 1 : Math.max(0, stones - 1);
  }

  console.log(stones);
}

main();
