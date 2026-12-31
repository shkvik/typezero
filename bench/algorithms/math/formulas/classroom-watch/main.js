import { readInt } from "../../../shared/shared.js";

const sum = readInt();
const found = [];

for (let number = Math.max(1, sum - 100); number <= sum; number++) {
  let own = number;

  for (let rest = number; rest > 0; rest = Math.trunc(rest / 10)) {
    own += rest % 10;
  }

  if (own === sum) {
    found.push(number);
  }
}

console.log(found.length);

for (const number of found) {
  console.log(number);
}
