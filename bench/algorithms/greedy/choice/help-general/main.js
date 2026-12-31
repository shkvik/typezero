import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();
const least = Math.min(rows, columns);
const most = Math.max(rows, columns);

function soldiers() {
  if (least === 1) {
    return most;
  }

  if (least === 2) {
    return Math.trunc(most / 4) * 4 + Math.min(most % 4, 2) * 2;
  }

  return Math.trunc((rows * columns + 1) / 2);
}

console.log(soldiers());
