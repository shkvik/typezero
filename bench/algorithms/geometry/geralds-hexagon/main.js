import { readInts } from "../../shared/shared.js";

const sides = readInts();
const whole = sides[0] + sides[1] + sides[2];

function main() {
  let triangles = whole * whole;

  for (const side of [sides[0], sides[2], sides[4]]) {
    triangles -= side * side;
  }

  console.log(triangles);
}

main();
