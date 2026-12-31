import { readPair } from "../../../shared/shared.js";

const [most, polygons] = readPair();

if (polygons === 1) {
  console.log(3);
} else {
  const totient = [];

  for (let number = 0; number <= most; number++) {
    totient.push(number);
  }

  for (let number = 2; number <= most; number++) {
    if (totient[number] === number) {
      for (let other = number; other <= most; other += number) {
        totient[other] += -Math.trunc(totient[other] / number);
      }
    }
  }

  const chosen = totient
    .slice(3)
    .sort((a, b) => a - b)
    .slice(0, Math.max(0, polygons));

  console.log(chosen.reduce((sum, own) => sum + own, 2));
}
