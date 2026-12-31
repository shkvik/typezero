import { readTriple } from "../../shared/shared.js";

const kDirect = 16;
const kMany = 2_000_000_000_000_000_000;
const [number, order, limit] = readTriple();

function strings() {
  const result = ["0", "1"];

  while (result.length <= kDirect) {
    const before = result[result.length - 2] ?? "";
    const last = result[result.length - 1] ?? "";

    result.push(`${before}${last}`);
  }

  return result;
}

const words = strings();

function occurrences(text, part) {
  let count = 0;

  for (
    let from = text.indexOf(part);
    from >= 0;
    from = text.indexOf(part, from + 1)
  ) {
    count++;
  }

  return count;
}

function count(part) {
  const direct = words.map((word) => occurrences(word, part));

  if (number <= kDirect) {
    return direct[number];
  }

  const cross = [0, 1].map((shift) => {
    const place = kDirect - shift;
    const whole = direct[place];

    return whole - direct[place - 1] - direct[place - 2];
  });
  let before = direct[kDirect - 1];
  let last = direct[kDirect];

  for (let index = kDirect + 1; index <= number; index++) {
    const next = before + last + cross[(index - kDirect) % 2];

    before = last;
    last = Math.min(next, kMany);
  }

  return last;
}

function suffix() {
  const whole = words[Math.min(number, kDirect)] ?? "";
  let rest = order;
  let result = "";

  while (result.length < limit) {
    if (result !== "" && whole.endsWith(result)) {
      rest--;

      if (rest === 0) {
        return result;
      }
    }

    const zeros = count(`${result}0`);

    if (rest <= zeros) {
      result += "0";
    } else {
      rest -= zeros;
      result += "1";
    }
  }

  return result;
}

console.log(suffix());
