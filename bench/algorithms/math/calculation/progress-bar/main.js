import { readTriple } from "../../../shared/shared.js";

const [squares, most, percent] = readTriple();

function main() {
  let left = Math.trunc((squares * most * percent) / 100);
  const bar = [];

  for (let index = 0; index < squares; index++) {
    const own = Math.min(most, left);

    bar.push(own);
    left -= own;
  }

  console.log(bar.join(" "));
}

main();
