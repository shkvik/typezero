import { readPair } from "../../../shared/shared.js";

const [walruses, chips] = readPair();

function main() {
  let left = chips;
  let place = 1;

  while (left >= place) {
    left -= place;
    place = place === walruses ? 1 : place + 1;
  }

  console.log(left);
}

main();
