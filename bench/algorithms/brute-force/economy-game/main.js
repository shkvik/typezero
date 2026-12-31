import { readInt } from "../../shared/shared.js";

const score = readInt();

function main() {
  let isPossible = false;

  for (let houses = 0; houses <= score; houses += 1234567) {
    for (let cars = houses; cars <= score; cars += 123456) {
      if ((score - cars) % 1234 === 0) {
        isPossible = true;
      }
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
