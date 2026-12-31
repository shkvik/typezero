import { readInt } from "../../shared/shared.js";

const sum = readInt();

function main() {
  let fours = 0;

  while (fours * 4 <= sum && (sum - fours * 4) % 7 !== 0) {
    fours++;
  }

  if (fours * 4 > sum) {
    console.log(-1);
  } else {
    const sevens = Math.trunc((sum - fours * 4) / 7);

    console.log(
      `${"4".repeat(Math.max(0, fours))}${"7".repeat(Math.max(0, sevens))}`,
    );
  }
}

main();
