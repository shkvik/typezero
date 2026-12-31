import { multiply, power, readText } from "../../../shared/shared.js";

const kModulo = 1000000007;
const bits = readText();

function main() {
  let value = 0;

  for (const bit of bits) {
    value = (value * 2 + (bit === "1" ? 1 : 0)) % kModulo;
  }

  console.log(multiply(value, power(2, bits.length - 1, kModulo), kModulo));
}

main();
