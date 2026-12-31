import { readPair } from "../../../shared/shared.js";

const [cities, tank] = readPair();

function main() {
  let price = Math.min(tank, cities - 1);

  for (let city = 2; city <= cities - tank; city++) {
    price += city;
  }

  console.log(price);
}

main();
