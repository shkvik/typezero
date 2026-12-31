import { readInts } from "../../shared/shared.js";

const first = readInts();
const second = readInts();
const xs = (points) => points.filter((_, index) => index % 2 === 0);
const ys = (points) => points.filter((_, index) => index % 2 === 1);
const middle = Math.trunc(xs(second).reduce((sum, x) => sum + x, 0) / 4);
const height = Math.trunc(ys(second).reduce((sum, y) => sum + y, 0) / 4);
const radius = Math.max(0, ...xs(second).map((x) => Math.abs(x - middle)));

function main() {
  let isCommon = false;

  for (
    let x = Math.min(100, ...xs(first));
    x <= Math.max(-100, ...xs(first));
    x++
  ) {
    for (
      let y = Math.min(100, ...ys(first));
      y <= Math.max(-100, ...ys(first));
      y++
    ) {
      if (Math.abs(x - middle) + Math.abs(y - height) <= radius) {
        isCommon = true;
      }
    }
  }

  console.log(isCommon ? "YES" : "NO");
}

main();
