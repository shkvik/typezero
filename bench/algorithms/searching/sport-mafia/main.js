import { readPair } from "../../shared/shared.js";

const [moves, candies] = readPair();

function main() {
  let puts = 1;

  while (Math.trunc((puts * (puts + 1)) / 2) - (moves - puts) < candies) {
    puts++;
  }

  console.log(moves - puts);
}

main();
