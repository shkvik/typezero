import { readPair } from "../../../shared/shared.js";

const [base, divisor] = readPair();

function digitsFor(part) {
  let rest = 1;

  for (let count = 1; count <= 10 && part > 0; count++) {
    rest = (rest * base) % part;

    if (rest === 0) {
      return count;
    }
  }

  return 0;
}

function typeOf(part) {
  if (digitsFor(part) > 0) {
    return "2-type";
  }

  if (part > 0 && (base - 1) % part === 0) {
    return "3-type";
  }

  return part > 0 && (base + 1) % part === 0 ? "11-type" : "7-type";
}

function isMixed() {
  let rest = divisor;

  for (let factor = 2; factor <= divisor; factor++) {
    let part = 1;

    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      part *= factor;
    }

    if (part > 1 && typeOf(part) === "7-type") {
      return false;
    }
  }

  return true;
}

const type = typeOf(divisor);

if (type === "7-type") {
  console.log(isMixed() ? "6-type" : "7-type");
} else {
  console.log(type);
}

if (type === "2-type") {
  console.log(digitsFor(divisor));
}
