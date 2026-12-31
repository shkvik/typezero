import { readText } from "../../shared/shared.js";

const counts = { 4: 0, 7: 0 };

for (const digit of readText()) {
  if (digit === "4" || digit === "7") {
    counts[digit]++;
  }
}

if (counts["4"] + counts["7"] === 0) {
  console.log(-1);
} else {
  console.log(counts["4"] >= counts["7"] ? 4 : 7);
}
