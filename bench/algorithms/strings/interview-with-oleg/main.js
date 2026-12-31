import { readInt, readText } from "../../shared/shared.js";

readInt();

const text = readText();

function main() {
  let place = 0;
  let result = "";

  while (place < text.length) {
    if (text.slice(place, place + 3) === "ogo") {
      place += 3;

      while (text.slice(place, place + 2) === "go") {
        place += 2;
      }

      result += "***";
    } else {
      result += text.slice(place, place + 1);
      place++;
    }
  }

  console.log(result);
}

main();
