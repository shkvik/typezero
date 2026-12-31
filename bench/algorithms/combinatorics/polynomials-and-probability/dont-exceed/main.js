import { multiply, power, readInt, readText } from "../../../shared/shared.js";

const kModulo = 998244353;
const kUnit = 1000000;

function readMicros() {
  const [whole = "0", part = ""] = readText().split(".");
  const micros = Number(part.padEnd(6, "0"));

  return Number(whole) * kUnit + micros;
}

const count = readInt();
const limits = [];

for (let index = 0; index < count; index++) {
  limits.push(readMicros());
}

const offsets = [...new Set([0, ...limits.map((limit) => limit % kUnit)])].sort(
  (a, b) => a - b,
);
const parts = offsets.length;
const inverses = [0, 1];

for (let index = 2; index <= count + 2; index++) {
  inverses.push(power(index, kModulo - 2, kModulo));
}

const unit = power(kUnit, kModulo - 2, kModulo);
const starts = [];

for (let whole = 0; whole <= count; whole++) {
  starts.push(...offsets.map((offset) => whole * kUnit + offset));
}

const endOf = (index) => starts[index + 1];

function integral(poly) {
  const result = [0];

  for (const [degree, value] of poly.entries()) {
    result.push(multiply(value, inverses[degree + 1], kModulo));
  }

  return result;
}

function valueAt(poly, place) {
  let value = 0;

  for (let degree = poly.length - 1; degree >= 0; degree--) {
    value = (multiply(value, place, kModulo) + poly[degree]) % kModulo;
  }

  return value;
}

function widthOf(index) {
  return multiply(endOf(index) - starts[index], unit, kModulo) % kModulo;
}

const segments = count * parts;

function main() {
  let density = [];

  for (let index = 0; index < segments; index++) {
    const isInside = index < parts && endOf(index) <= limits[0];

    density.push(isInside ? [1] : []);
  }

  for (const limit of limits.slice(1)) {
    const sums = density.map((poly) => integral(poly));
    const wholes = sums.map((poly, index) => valueAt(poly, widthOf(index)));
    const next = [];

    for (let index = 0; index < segments; index++) {
      if (endOf(index) > limit) {
        next.push([]);
        continue;
      }

      const own = sums[index] ?? [];
      const before = sums[index - parts] ?? [];
      const result = new Array(Math.max(own.length, before.length, 1)).fill(0);

      for (const [degree, value] of own.entries()) {
        result[degree] += value;
      }

      for (const [degree, value] of before.entries()) {
        result[degree] += kModulo - value;
      }

      for (let other = Math.max(0, index - parts); other < index; other++) {
        result[0] += wholes[other];
      }

      next.push(result.map((value) => value % kModulo));
    }

    density = next;
  }

  let total = 0;

  for (const [index, poly] of density.entries()) {
    total += valueAt(integral(poly), widthOf(index));
  }

  console.log(total % kModulo);
}

main();
