import { readText } from "../../shared/shared.js";

readText();

const commands = readText();

function main() {
  let returns = 0;

  for (let from = 0; from < commands.length; from++) {
    let x = 0;
    let y = 0;

    for (const command of commands.slice(from)) {
      x += command === "R" ? 1 : command === "L" ? -1 : 0;
      y += command === "U" ? 1 : command === "D" ? -1 : 0;
      returns += x === 0 && y === 0 ? 1 : 0;
    }
  }

  console.log(returns);
}

main();
