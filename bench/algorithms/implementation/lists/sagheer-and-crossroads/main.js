import { readInts } from "../../../shared/shared.js";

const lights = [...readInts(), ...readInts(), ...readInts(), ...readInts()];
const isGreen = (part, lane) => lights[(part % 4) * 4 + lane] === 1;

function main() {
  let isPossible = false;

  for (let part = 0; part < 4; part++) {
    const hasCar =
      isGreen(part, 0) ||
      isGreen(part, 1) ||
      isGreen(part, 2) ||
      isGreen(part + 1, 0) ||
      isGreen(part + 2, 1) ||
      isGreen(part + 3, 2);

    if (isGreen(part, 3) && hasCar) {
      isPossible = true;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
