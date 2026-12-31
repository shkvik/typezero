import { readInt } from "../../../shared/shared.js";

function main() {
  let move = readInt() % 6;
  let shell = readInt();

  while (move > 0) {
    const left = move % 2 === 1 ? 0 : 1;

    if (shell === left) {
      shell = left + 1;
    } else if (shell === left + 1) {
      shell = left;
    }

    move--;
  }

  console.log(shell);
}

main();
