import { readText } from "../../../shared/shared.js";

const kDigits = 52;
const known = new Map();

function minus(one, other) {
  const digits = [];
  let borrow = 0;

  for (let place = kDigits - 1; place >= 0; place--) {
    const first = "0123456789".indexOf(one.at(place) ?? "0");
    const second = "0123456789".indexOf(other.at(place) ?? "0");
    const value = first - second - borrow;

    borrow = value < 0 ? 1 : 0;
    digits.push(String(value < 0 ? value + 10 : value));
  }

  digits.reverse();

  return digits.join("");
}

function ones(number, size) {
  if (size === 1) {
    return Number(number.slice(-3));
  }

  const code = `${size} ${number}`;
  const ready = known.get(code);

  if (ready !== undefined) {
    return ready;
  }

  const unit = "1".repeat(Math.max(0, size)).padStart(kDigits, "0");
  let rest = number;
  let count = 0;

  while (rest >= unit) {
    rest = minus(rest, unit);
    count++;
  }

  const under = count * size + ones(rest, size - 1);
  const over = (count + 1) * size + ones(minus(unit, rest), size - 1);
  const best = Math.min(under, over);

  known.set(code, best);

  return best;
}

console.log(ones(readText().padStart(kDigits, "0"), kDigits - 1));
