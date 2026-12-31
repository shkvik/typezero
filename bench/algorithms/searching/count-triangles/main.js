import { readInts } from "../../shared/shared.js";

const sides = readInts();
const a = sides[0];
const b = sides[1];
const c = sides[2];
const d = sides[3];
const changes = new Array(b + c + 2).fill(0);

for (let first = a; first <= b; first++) {
  changes[first + b] += 1;
  changes[first + c + 1] += -1;
}

function main() {
  let ways = 0;
  let triangles = 0;

  for (const [sum, change] of changes.entries()) {
    ways += change;
    triangles += ways * Math.max(0, Math.min(d, sum - 1) - c + 1);
  }

  console.log(triangles);
}

main();
