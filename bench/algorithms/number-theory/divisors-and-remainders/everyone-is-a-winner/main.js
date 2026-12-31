import { readInt } from "../../../shared/shared.js";

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const rating = readInt();
  const values = new Set([0]);

  for (let people = 1; people * people <= rating; people++) {
    values.add(Math.trunc(rating / people));
    values.add(people);
  }

  const sorted = [...values].sort((a, b) => a - b);

  console.log(sorted.length);
  console.log(sorted.join(" "));
}
