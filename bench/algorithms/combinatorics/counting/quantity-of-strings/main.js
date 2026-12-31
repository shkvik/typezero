import { power, readTriple } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [length, letters, part] = readTriple();

function free() {
  if (part === 1 || part > length) {
    return length;
  }

  if (part === length) {
    return Math.trunc((length + 1) / 2);
  }

  return part % 2 === 1 ? 2 : 1;
}

console.log(power(letters, free(), kModulo));
