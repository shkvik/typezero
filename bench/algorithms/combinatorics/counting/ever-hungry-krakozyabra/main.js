import { readWords } from "../../../shared/shared.js";

class Tails {
  constructor(lower, upper) {
    const toDigits = (text) => [...text].map((digit) => Number(digit));

    this.count = 0;
    this.lower = toDigits(lower.padStart(upper.length, "0"));
    this.upper = toDigits(upper);
    this.digits = new Array(10).fill(0);
  }

  run() {
    this.choose(1, this.upper.length);

    return this.count;
  }

  choose(digit, left) {
    if (digit > 9) {
      this.digits[0] += left;

      if (left < this.upper.length && this.fits(0, true, true)) {
        this.count++;
      }

      this.digits[0] += -left;

      return;
    }

    for (let taken = 0; taken <= left; taken++) {
      this.digits[digit] += taken;
      this.choose(digit + 1, left - taken);
      this.digits[digit] += -taken;
    }
  }

  fits(place, isLow, isHigh) {
    if ((!isLow && !isHigh) || place === this.upper.length) {
      return true;
    }

    const from = isLow ? this.lower[place] : 0;
    const to = isHigh ? this.upper[place] : 9;

    for (let digit = from; digit <= to; digit++) {
      if (this.digits[digit] === 0) {
        continue;
      }

      this.digits[digit] += -1;

      const isFound = this.fits(
        place + 1,
        isLow && digit === from,
        isHigh && digit === to,
      );

      this.digits[digit] += 1;

      if (isFound) {
        return true;
      }
    }

    return false;
  }
}

const [lower = "", upper = ""] = readWords();

console.log(new Tails(lower, upper).run());
