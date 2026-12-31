import {
  Factorials,
  multiply,
  power,
  readInt,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const cells = readInt();
const factorials = new Factorials(cells, kModulo);

function main() {
  let games = 0;

  for (let empty = cells % 2; 2 * empty <= cells; empty += 2) {
    const letters = cells - empty;
    const share = multiply(
      cells,
      power(letters, kModulo - 2, kModulo),
      kModulo,
    );
    const places = multiply(share, factorials.choose(letters, empty), kModulo);

    games =
      (games + 2 * multiply(places, factorials.of(letters), kModulo)) % kModulo;
  }

  console.log(games);
}

main();
