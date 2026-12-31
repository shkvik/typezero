import { readInt } from "../../../shared/shared.js";

const size = readInt();

function main() {
  let small = 1;
  let large = 2;

  while (large < size) {
    const even = small % 2 === 0 ? small : large;

    small += even + 1;
    large += even + 1;
  }

  console.log(size === small || size === large ? 1 : 0);
}

main();
