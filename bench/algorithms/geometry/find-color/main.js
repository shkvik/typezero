import { readPair } from "../../shared/shared.js";

const [x, y] = readPair();
const squared = x * x + y * y;

function main() {
  let radius = 0;

  while ((radius + 1) * (radius + 1) <= squared) {
    radius++;
  }

  const isEven = radius % 2 === 0;
  const isBlack = radius * radius === squared || (x * y > 0 ? isEven : !isEven);

  console.log(isBlack ? "black" : "white");
}

main();
