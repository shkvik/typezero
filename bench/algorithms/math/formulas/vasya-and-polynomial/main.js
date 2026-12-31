import { maxBig, readBigTriple } from "../../../shared/shared.js";

const [point, value, twice] = readBigTriple();

function isSolved() {
  if (value < 2n || twice < value) {
    return false;
  }

  let sum = 0n;
  let scale = 1n;
  let isLarge = false;

  for (let rest = twice; rest > 0n; rest /= value) {
    const digit = rest % value;

    if (digit > 0n) {
      if (isLarge || digit > (value - sum) / maxBig(1n, scale)) {
        return false;
      }

      sum += digit * scale;
    }

    if (isLarge || scale > value / maxBig(1n, point)) {
      isLarge = true;
    } else {
      scale *= point;
    }
  }

  return sum === value;
}

function isPower() {
  if (value < 2n) {
    return false;
  }

  let rest = twice;
  let count = 0n;

  while (rest % value === 0n && rest > 0n) {
    rest /= value;
    count++;
  }

  return rest === 1n && count >= 2n;
}

if (value === 1n && point === 1n) {
  console.log(twice === 1n ? "inf" : "0");
} else {
  let count = value === twice ? 1n : 0n;

  if (isSolved()) {
    count++;
  }

  if (point === 1n && isPower()) {
    count++;
  }

  console.log(String(count));
}
