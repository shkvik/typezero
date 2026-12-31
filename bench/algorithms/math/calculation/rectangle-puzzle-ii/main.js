import { readInts } from "../../../shared/shared.js";

const [n = 1, m = 1, x = 0, y = 0, a = 1, b = 1] = readInts();

function common(one, other) {
  return other === 0 ? one : common(other, one % other);
}

const shared = Math.max(1, common(a, b));
const wide = Math.max(1, Math.trunc(a / shared));
const high = Math.max(1, Math.trunc(b / shared));
const times = Math.min(Math.trunc(n / wide), Math.trunc(m / high));
const width = times * wide;
const height = times * high;
const left = Math.min(Math.max(0, x - Math.trunc((width + 1) / 2)), n - width);
const low = Math.min(Math.max(0, y - Math.trunc((height + 1) / 2)), m - height);

console.log(`${left} ${low} ${left + width} ${low + height}`);
