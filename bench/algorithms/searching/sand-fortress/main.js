import { readBigPair } from "../../shared/shared.js";

const [packs, fence] = readBigPair();

function spots() {
  if (fence >= 2000000000n || (fence * (fence + 1n)) / 2n >= packs) {
    let low = 0n;
    let high = 2000000000n;

    while (high - low > 1n) {
      const middle = (low + high) / 2n;

      if ((middle * (middle + 1n)) / 2n >= packs) {
        high = middle;
      } else {
        low = middle;
      }
    }

    return high;
  }

  const wall = (fence * (fence - 1n)) / 2n;
  let low = fence;
  let high = 2000000000n;

  while (high - low > 1n) {
    const middle = (low + high) / 2n;

    if (middle * middle - wall <= packs) {
      low = middle;
    } else {
      high = middle;
    }
  }

  const rest = packs - (low * low - wall);
  const extra = low > 0n ? (rest + low - 1n) / low : 0n;

  return 2n * low - fence + extra;
}

console.log(String(spots()));
