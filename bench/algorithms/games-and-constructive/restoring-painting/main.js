import { readInts } from "../../shared/shared.js";

const [most = 0, a = 0, b = 0, c = 0, d = 0] = readInts();
const isFine = (value) => value >= 1 && value <= most;

function main() {
  let corners = 0;

  for (let corner = 1; corner <= most; corner++) {
    if (
      isFine(corner + b - c) &&
      isFine(corner + a - d) &&
      isFine(corner + a + b - c - d)
    ) {
      corners++;
    }
  }

  console.log(corners * most);
}

main();
