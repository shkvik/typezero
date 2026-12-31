import { readInt, readInts } from "../../../shared/shared.js";

const lefts = [];
const bottoms = [];
const rights = [];
const tops = [];

function main() {
  let area = 0;

  for (let count = readInt(); count > 0; count--) {
    const corners = readInts();
    const left = corners[0];
    const bottom = corners[1];
    const right = corners[2];
    const top = corners[3];

    lefts.push(left);
    bottoms.push(bottom);
    rights.push(right);
    tops.push(top);
    area += (right - left) * (top - bottom);
  }

  const kFar = 1_000_000;
  const width = Math.max(0, ...rights) - Math.min(kFar, ...lefts);
  const height = Math.max(0, ...tops) - Math.min(kFar, ...bottoms);

  console.log(width === height && area === width * height ? "YES" : "NO");
}

main();
