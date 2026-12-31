import { readInt } from "../../../shared/shared.js";

const base = readInt();
const number = readInt();

function main() {
  let value = base;
  let importance = 0;

  while (value < number) {
    value *= base;
    importance++;
  }

  if (value === number) {
    console.log("YES");
    console.log(importance);
  } else {
    console.log("NO");
  }
}

main();
