import { readBigTriple } from "../../shared/shared.js";

function powersBetween(from, to, base) {
  const powers = [];

  if (base <= 1n) {
    return powers;
  }

  for (let power = 1n; ; power *= base) {
    if (power >= from) {
      powers.push(power);
    }
    if (power > to / base) {
      break;
    }
  }

  return powers;
}

const [from, to, base] = readBigTriple();
const powers = powersBetween(from, to, base);

console.log(BigInt(powers.length) > 0n ? powers.join(" ") : "-1");
