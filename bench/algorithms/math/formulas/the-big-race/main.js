import { minBig, readBigTriple } from "../../../shared/shared.js";

function common(a, b) {
  return b === 0n ? a : common(b, a % b);
}

const [most, first, second] = readBigTriple();

function ties() {
  const least = minBig(first, second);
  const divisor = common(first, second);

  if (divisor <= 0n || second <= 0n) {
    return 0n;
  }

  const part = first / divisor;

  if (part > most / second) {
    return minBig(most, least - 1n);
  }

  const cycle = part * second;

  if (cycle <= 0n) {
    return 0n;
  }

  return (most / cycle) * least + minBig(least, (most % cycle) + 1n) - 1n;
}

const count = ties();
const shared = common(count, most);

if (shared > 0n) {
  console.log(`${count / shared}/${most / shared}`);
}
