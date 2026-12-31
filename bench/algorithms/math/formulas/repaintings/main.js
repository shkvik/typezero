import { readInt, readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();
const times = readInt();

function painted(layer) {
  const height = rows - 2 * layer;
  const width = columns - 2 * layer;

  return height > 0 && width > 0 ? Math.trunc((height * width + 1) / 2) : 0;
}

console.log(painted(times - 1) - painted(times));
