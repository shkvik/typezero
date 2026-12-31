import { readBigPair, readBigTriple } from "../../../shared/shared.js";

const [hours, minutes, digits] = readBigTriple();
const [h1, m1] = readBigPair();
const [h2, m2] = readBigPair();
const nonZero = (value) =>
  BigInt([...String(value)].filter((digit) => digit !== "0").length);
const turned = nonZero(minutes - 1n);

function changes(last, needed) {
  let unit = 1n;

  for (let step = 1n; step < needed; step++) {
    unit *= 10n;

    if (unit > last) {
      return 0n;
    }
  }

  return unit > 0n ? last / unit : 0n;
}

function seen(hour, minute) {
  return (
    hour * changes(minutes - 1n, digits) +
    changes(minute, digits) +
    changes(hour, digits - turned)
  );
}

const whole =
  seen(hours - 1n, minutes - 1n) +
  (nonZero(hours - 1n) + turned >= digits ? 1n : 0n);
const isNext = h2 < h1 || (h2 === h1 && m2 < m1);

console.log(String(seen(h2, m2) - seen(h1, m1) + (isNext ? whole : 0n)));
