import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const totals = [0, 0, 0];

for (const [index, times] of readInts().entries()) {
  totals[index % 3] += times;
}

const most = Math.max(0, ...totals);

console.log(["chest", "biceps", "back"][totals.indexOf(most)]);
