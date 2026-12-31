import { readText } from "../../../shared/shared.js";

function main() {
  let result = 0;
  let operand = 0;
  let sign = 1;

  for (const symbol of readText()) {
    if (symbol === "+" || symbol === "-") {
      result += sign * operand;
      operand = symbol === "+" ? -5 : -3;
      sign = symbol === "+" ? 1 : -1;
    } else {
      operand = operand * 10 + Number(symbol);
    }
  }

  console.log(result + sign * operand);
}

main();
