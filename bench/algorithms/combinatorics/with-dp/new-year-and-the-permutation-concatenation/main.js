import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 998244353;
const size = readInt();

function main() {
  let share = 1;
  let lost = 0;

  for (let factor = size; factor > 1; factor--) {
    share = multiply(share, factor, kModulo);
    lost = (lost + share) % kModulo;
  }

  console.log((multiply(share, size, kModulo) - lost + kModulo) % kModulo);
}

main();
