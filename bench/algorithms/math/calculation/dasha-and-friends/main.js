import { readInts, readPair } from "../../../shared/shared.js";

const [, length] = readPair();
const first = readInts().join(" ");
const second = readInts();

function main() {
  let isSame = false;

  for (let shift = 0; shift < length; shift++) {
    const moved = second
      .map((place) => (place + shift) % Math.max(1, length))
      .sort((a, b) => a - b);

    if (moved.join(" ") === first) {
      isSame = true;
    }
  }

  console.log(isSame ? "YES" : "NO");
}

main();
