import { readInt, readText } from "../../../shared/shared.js";

readInt();

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));

function isLucky(wanted) {
  let sum = 0;
  let parts = 0;

  for (const digit of digits) {
    sum += digit;

    if (sum === wanted && (wanted > 0 || digit === 0)) {
      sum = 0;
      parts++;
    } else if (sum > wanted) {
      return false;
    }
  }

  return sum === 0 && parts >= 2;
}

function main() {
  let isFound = false;

  for (let wanted = 0; wanted <= 900; wanted++) {
    isFound ||= isLucky(wanted);
  }

  console.log(isFound ? "YES" : "NO");
}

main();
