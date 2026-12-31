import { readPair, readText } from "../../shared/shared.js";

const [, jump] = readPair();
const cells = readText();
const from = Math.min(cells.indexOf("G"), cells.indexOf("T"));
const to = Math.max(cells.indexOf("G"), cells.indexOf("T"));

function main() {
  let place = from;

  while (place < to && cells.at(place) !== "#") {
    place += Math.max(1, jump);
  }

  console.log(place === to ? "YES" : "NO");
}

main();
