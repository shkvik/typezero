import { readInt } from "../../../shared/shared.js";

const longest = readInt();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let triangles = 0;

  for (let m = 2; m * m < longest; m++) {
    for (let k = (m % 2) + 1; k < m && m * m + k * k <= longest; k += 2) {
      const side = m * m + k * k;

      if (side > 0 && common(m, k) === 1) {
        triangles += Math.trunc(longest / side);
      }
    }
  }

  console.log(triangles);
}

main();
