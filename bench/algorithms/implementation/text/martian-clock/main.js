import { readText } from "../../../shared/shared.js";

const kDigits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
const toDigits = (part) => [...part].map((digit) => kDigits.indexOf(digit));
const [first = "", second = ""] = readText().split(":");
const hours = toDigits(first);
const minutes = toDigits(second);

function valueIn(digits, radix) {
  return digits.reduce((value, digit) => value * radix + digit, 0);
}

const smallest = Math.max(1, ...hours, ...minutes) + 1;
const isTime = (radix) =>
  valueIn(hours, radix) < 24 && valueIn(minutes, radix) < 60;

if (isTime(100)) {
  console.log(-1);
} else {
  const radixes = [];

  for (let radix = smallest; isTime(radix); radix++) {
    radixes.push(radix);
  }

  console.log(radixes.length === 0 ? "0" : radixes.join(" "));
}
