import { readInt, readInts } from "../../../shared/shared.js";

const count = readInt();
const grades = readInts().sort((a, b) => a - b);

function main() {
  let sum = grades.reduce((total, grade) => total + grade, 0);
  let works = 0;

  while (2 * sum < 9 * count) {
    sum += 5 - grades[works];
    works++;
  }

  console.log(works);
}

main();
