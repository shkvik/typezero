import { readPair } from "../../shared/shared.js";

const [first, second] = readPair();
const counts = [0, 0, 0];

for (let dice = 1; dice <= 6; dice++) {
  const lead = Math.abs(dice - second) - Math.abs(dice - first);

  counts[lead > 0 ? 0 : lead === 0 ? 1 : 2] += 1;
}

console.log(counts.join(" "));
