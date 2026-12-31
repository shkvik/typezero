import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const holds = readInts();
const difficulties = [];

for (let removed = 1; removed + 1 < holds.length; removed++) {
  const kept = holds.filter((_, index) => index !== removed);
  const gaps = kept.map((hold, index) =>
    index > 0 ? hold - kept[index - 1] : 0,
  );

  difficulties.push(Math.max(0, ...gaps));
}

console.log(Math.min(1000, ...difficulties));
