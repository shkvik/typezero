import { readPair } from "../../../shared/shared.js";

const [a, b] = readPair();

if (a === b) {
  console.log("infinity");
} else {
  const gap = a - b;
  let count = 0;

  for (let divisor = 1; divisor * divisor <= gap; divisor++) {
    if (gap % divisor === 0) {
      const other = Math.trunc(gap / divisor);

      count += divisor > b ? 1 : 0;
      count += other > b && other !== divisor ? 1 : 0;
    }
  }

  console.log(count);
}
