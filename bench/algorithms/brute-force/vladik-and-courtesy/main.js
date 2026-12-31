import { readPair } from "../../shared/shared.js";

const [vladik, valera] = readPair();

function main() {
  let first = vladik;
  let second = valera;
  let count = 1;

  while (true) {
    if (first < count) {
      console.log("Vladik");
      break;
    }

    first -= count;
    count++;

    if (second < count) {
      console.log("Valera");
      break;
    }

    second -= count;
    count++;
  }
}

main();
