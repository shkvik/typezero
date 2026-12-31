import { readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, x = 1, y = 1] = readInts();

function common(one, other) {
  return other === 0 ? one : common(other, one % other);
}

const shared = common(x, y);

if (shared > 0) {
  const width = Math.trunc(x / shared);
  const height = Math.trunc(y / shared);

  if (width > 0 && height > 0) {
    const times = Math.min(Math.trunc(a / width), Math.trunc(b / height));

    console.log(`${times * width} ${times * height}`);
  }
}
