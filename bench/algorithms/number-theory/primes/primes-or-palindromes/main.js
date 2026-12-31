import { readPair } from "../../../shared/shared.js";

const kSize = 1300000;

function isPalindrome(value) {
  let left = value;
  let backwards = 0;

  while (left > 0) {
    backwards = backwards * 10 + (left % 10);
    left = Math.trunc(left / 10);
  }

  return backwards === value;
}

function largest(top, bottom) {
  const isComposite = new Array(kSize).fill(false);
  let primes = 0;
  let palindromes = 0;
  let best = 0;

  for (let value = 1; value < kSize; value++) {
    if (value > 1 && isComposite[value] === false) {
      primes++;

      for (
        let place = value * value;
        place < isComposite.length;
        place += value
      ) {
        if (place >= 0) {
          isComposite[place] = true;
        }
      }
    }
    if (isPalindrome(value)) {
      palindromes++;
    }
    if (primes * bottom <= top * palindromes) {
      best = value;
    }
  }

  return best;
}

const [top, bottom] = readPair();

console.log(largest(top, bottom));
