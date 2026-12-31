import { readWords } from "../../../shared/shared.js";

const [x = 1, y = 1, z = 1] = readWords().map((word) =>
  Number(word.replaceAll(".", "")),
);

function log(tenths) {
  return Math.log(Math.max(1, tenths) / 10.0);
}

function keyOf(base, size) {
  if (base === 10) {
    return { sign: 0, size: 0.0 };
  }

  const own = Math.max(0.000001, Math.abs(log(base)));

  return base > 10
    ? { sign: 1, size: size + Math.log(own) }
    : { sign: -1, size: -size - Math.log(own) };
}

function tower(base, middle, top) {
  return keyOf(base, (top / 10.0) * log(middle));
}

function product(base, one, other) {
  return keyOf(base, log(one) + log(other));
}

const keys = [
  tower(x, y, z),
  tower(x, z, y),
  product(x, y, z),
  product(x, z, y),
  tower(y, x, z),
  tower(y, z, x),
  product(y, x, z),
  product(y, z, x),
  tower(z, x, y),
  tower(z, y, x),
  product(z, x, y),
  product(z, y, x),
];
const names = [
  "x^y^z",
  "x^z^y",
  "(x^y)^z",
  "(x^z)^y",
  "y^x^z",
  "y^z^x",
  "(y^x)^z",
  "(y^z)^x",
  "z^x^y",
  "z^y^x",
  "(z^x)^y",
  "(z^y)^x",
];
const isLess = (one, other) =>
  one.sign < other.sign ||
  (one.sign === other.sign && one.size + 0.00000000001 < other.size);
const best = keys.findIndex((key) => !keys.some((other) => isLess(key, other)));

console.log(names[best] ?? "");
