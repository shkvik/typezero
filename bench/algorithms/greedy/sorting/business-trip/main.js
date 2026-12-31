import { readInt, readInts } from "../../../shared/shared.js";

const wanted = readInt();
const growth = readInts().toSorted((first, second) => second - first);

function fewestMonths() {
  let height = 0;

  for (let months = 0; months <= growth.length; months++) {
    if (height >= wanted) {
      return months;
    }

    height += growth[months] ?? 0;
  }

  return -1;
}

console.log(fewestMonths());
