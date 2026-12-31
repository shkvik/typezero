import { minBig, readBigInt } from "../../shared/shared.js";

function placeAfter(moves) {
  let low = 0n;
  let high = 1000000000n;

  while (low < high) {
    const ring = (low + high + 1n) / 2n;

    if (3n * ring * (ring + 1n) <= moves) {
      low = ring;
    } else {
      high = ring - 1n;
    }
  }

  const ring = low + 1n;
  let left = moves - 3n * low * (low + 1n);
  let x = 2n * low;
  let y = 0n;
  const legs = [
    { dx: 1n, dy: 2n, steps: 1n },
    { dx: -1n, dy: 2n, steps: ring - 1n },
    { dx: -2n, dy: 0n, steps: ring },
    { dx: -1n, dy: -2n, steps: ring },
    { dx: 1n, dy: -2n, steps: ring },
    { dx: 2n, dy: 0n, steps: ring },
    { dx: 1n, dy: 2n, steps: ring },
  ];

  for (const { dx, dy, steps } of legs) {
    const taken = minBig(steps, left);

    x += dx * taken;
    y += dy * taken;
    left -= taken;
  }

  return `${x} ${y}`;
}

console.log(String(placeAfter(readBigInt())));
