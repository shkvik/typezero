import { readInt } from "../../shared/shared.js";

const most = readInt();

function main() {
  let triangles = 0;

  for (let a = 1; a <= most; a++) {
    for (let b = a; b <= most; b++) {
      const c = a ^ b;

      if (c >= b && c <= most && a + b > c) {
        triangles++;
      }
    }
  }

  console.log(triangles);
}

main();
