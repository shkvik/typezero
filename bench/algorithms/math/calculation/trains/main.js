import { readPair } from "../../../shared/shared.js";

const [a, b] = readPair();

function main() {
  let toDasha = 0;
  let toMasha = 0;
  let first = a;
  let second = b;
  let time = 0;

  while (true) {
    const next = Math.min(first, second);
    const isDasha = first < second || (first === second && a > b);

    if (isDasha) {
      toDasha += next - time;
    } else {
      toMasha += next - time;
    }

    if (first === second) {
      break;
    }

    time = next;

    if (first === next) {
      first += a;
    } else {
      second += b;
    }
  }

  if (toDasha === toMasha) {
    console.log("Equal");
  } else {
    console.log(toDasha > toMasha ? "Dasha" : "Masha");
  }
}

main();
