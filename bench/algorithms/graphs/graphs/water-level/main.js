import { maxBig, readBigInts } from "../../../shared/shared.js";

const [start = 0n, low = 0n, high = 0n, time = 0n, used = 1n, added = 0n] =
  readBigInts();

function canKeep() {
  const room = high - low;
  let water = start - low;
  let days = time;

  if (used > added) {
    if (water + added > room) {
      water -= used;
      days--;
    }

    return water >= 0n && water / maxBig(1n, used - added) >= days;
  }

  const seen = new Array(Number(used)).fill(0n);

  while (days > 0n && used > 0n) {
    days -= water / used;
    water %= used;

    if (days <= 0n || (seen[water] ?? 0) === 1n) {
      return true;
    }

    if (water >= 0 && water < seen.length) {
      seen[water] = 1n;
    }

    if (water + added > room) {
      return false;
    }

    water += added;
  }

  return true;
}

console.log(canKeep() ? "Yes" : "No");
