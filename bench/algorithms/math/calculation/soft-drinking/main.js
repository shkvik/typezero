import { readInts } from "../../../shared/shared.js";

const [n = 1, k = 0, l = 0, c = 0, d = 0, p = 0, nl = 1, np = 1] = readInts();
const toasts = {
  drink: nl === 0 ? 0 : Math.trunc((k * l) / nl),
  limes: c * d,
  salt: np === 0 ? 0 : Math.trunc(p / np),
};
const fewest = Math.min(toasts.drink, toasts.limes, toasts.salt);

console.log(n === 0 ? 0 : Math.trunc(fewest / n));
