import { readInt } from "../../shared/shared.js";

const employees = readInt();

function main() {
  let ways = 0;

  for (let leaders = 1; leaders < employees; leaders++) {
    if (employees % leaders === 0) {
      ways++;
    }
  }

  console.log(ways);
}

main();
