import { readInt } from "../../../shared/shared.js";

const number = readInt();
const digitSum = (value) =>
  [...String(value)].reduce(
    (sum, digit) => sum + "0123456789".indexOf(digit),
    0,
  );

function main() {
  let nines = 0;

  while (nines * 10 + 9 <= number) {
    nines = nines * 10 + 9;
  }

  console.log(digitSum(nines) + digitSum(number - nines));
}

main();
