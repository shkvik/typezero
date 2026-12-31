import { multiply, power, readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [radius = 0, ...weights] = readInts();
const width = 2 * radius + 1;
const places = new Array(width * width).fill(-1);
const cells = [];

for (let cell = 0; cell < width * width; cell++) {
  const x = Math.trunc(cell / Math.max(1, width)) - radius;
  const y = (cell % Math.max(1, width)) - radius;

  if (x * x + y * y <= radius * radius) {
    places[cell] = cells.length;
    cells.push(cell);
  }
}

const size = cells.length;
const band = width + 1;
const stride = 2 * band + 2;
const rows = new Array(size * stride).fill(0);
const sum = weights.reduce((total, weight) => total + weight, 0);
const share = power(sum, kModulo - 2, kModulo);
const chances = weights.map((weight) => multiply(weight, share, kModulo));

for (const [row, cell] of cells.entries()) {
  const x = Math.trunc(cell / Math.max(1, width));
  const y = cell % Math.max(1, width);
  const goals = [
    x > 0 ? places[cell - width] : -1,
    y > 0 ? places[cell - 1] : -1,
    x + 1 < width ? places[cell + width] : -1,
    y + 1 < width ? places[cell + 1] : -1,
  ];

  rows[row * stride + band] = 1;
  rows[row * stride + stride - 1] = 1;

  for (const [index, goal] of goals.entries()) {
    if (goal >= 0) {
      const place = row * stride + band + goal - row;

      rows[place] = kModulo - chances[index];
    }
  }
}

for (let row = 0; row < size; row++) {
  const own = row * stride;
  const pivot = power(rows[own + band], kModulo - 2, kModulo);

  for (let below = row + 1; below <= row + band && below < size; below++) {
    const other = below * stride;
    const shift = row - below;
    const head = rows[other + band + shift];

    if (head === 0) {
      continue;
    }

    const factor = kModulo - multiply(head, pivot, kModulo);

    for (let step = 0; step <= band; step++) {
      const value = rows[own + band + step];

      if (value !== 0) {
        const place = other + band + shift + step;

        rows[place] =
          (rows[place] + multiply(factor, value, kModulo)) % kModulo;
      }
    }

    const last = other + stride - 1;
    const free = rows[own + stride - 1];

    rows[last] = (rows[last] + multiply(factor, free, kModulo)) % kModulo;
  }
}

const values = new Array(size).fill(0);

for (let row = size - 1; row >= 0; row--) {
  const own = row * stride;
  let rest = rows[own + stride - 1];

  for (let step = 1; step <= band && row + step < size; step++) {
    const value = rows[own + band + step];

    rest =
      (rest + multiply(kModulo - value, values[row + step], kModulo)) % kModulo;
  }

  values[row] = multiply(
    rest,
    power(rows[own + band], kModulo - 2, kModulo),
    kModulo,
  );
}

console.log(values[places[radius * width + radius]]);
