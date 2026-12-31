import { readInts, readTriple } from "../../shared/shared.js";

const [x, y, z] = readTriple();
const [x1, y1, z1] = readTriple();
const faces = readInts();

function main() {
  let sum = 0;

  const places = [y, z, x];
  const sides = [y1, z1, x1];

  for (const [index, place] of places.entries()) {
    sum += place < 0 ? faces[2 * index] : 0;
    sum += place > sides[index] ? faces[2 * index + 1] : 0;
  }

  console.log(sum);
}

main();
