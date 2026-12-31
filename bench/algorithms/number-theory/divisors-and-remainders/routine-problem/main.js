import { readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, c = 1, d = 1] = readInts();

function common(one, other) {
  return other === 0 ? one : common(other, one % other);
}

const first = a * d;
const second = b * c;
const large = Math.max(first, second);
const empty = large - Math.min(first, second);
const shared = Math.max(1, common(large, empty));

console.log(`${Math.trunc(empty / shared)}/${Math.trunc(large / shared)}`);
