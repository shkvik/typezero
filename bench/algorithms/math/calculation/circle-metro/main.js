import { readInts } from "../../../shared/shared.js";

const [stations = 0, a = 0, x = 0, b = 0, y = 0] = readInts();

function main() {
  let daniel = a;
  let vlad = b;
  let isMet = daniel === vlad;

  while (daniel !== x && vlad !== y) {
    daniel = daniel === stations ? 1 : daniel + 1;
    vlad = vlad === 1 ? stations : vlad - 1;

    if (daniel === vlad) {
      isMet = true;
    }
  }

  console.log(isMet ? "YES" : "NO");
}

main();
