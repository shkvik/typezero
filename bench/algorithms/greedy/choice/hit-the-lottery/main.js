import { readInt } from "../../../shared/shared.js";

function main() {
  let left = readInt();
  let bills = 0;

  for (const bill of [100, 20, 10, 5, 1]) {
    bills += Math.trunc(left / bill);
    left %= bill;
  }

  console.log(bills);
}

main();
