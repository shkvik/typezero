import { readText } from "../../../shared/shared.js";

function main() {
  let size = 0;

  for (const command of readText()) {
    size = (size * 16 + "><+-.,[]".indexOf(command) + 8) % 1000003;
  }

  console.log(size);
}

main();
