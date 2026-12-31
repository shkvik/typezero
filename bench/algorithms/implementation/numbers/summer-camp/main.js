import { readInt } from "../../../shared/shared.js";

const place = readInt();

function main() {
  let line = "";
  let number = 1;

  while (line.length < place) {
    line += String(number);
    number++;
  }

  console.log(line.at(place - 1) ?? "");
}

main();
