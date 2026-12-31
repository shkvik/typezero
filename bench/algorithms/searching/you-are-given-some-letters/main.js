import { readPair } from "../../shared/shared.js";

const [a, b] = readPair();

function periods() {
  const size = a + b;
  let count = 0;
  let first = 1;

  while (first <= size) {
    const times = Math.trunc(size / first);

    if (times <= 0) {
      break;
    }

    const last = Math.trunc(size / times);
    const leastA = Math.trunc((a + times) / (times + 1));
    const leastB = Math.trunc((b + times) / (times + 1));
    const mostA = Math.trunc(a / times);
    const mostB = Math.trunc(b / times);

    if (leastA <= mostA && leastB <= mostB) {
      const from = Math.max(first, leastA + leastB);
      const to = Math.min(last, mostA + mostB);

      count += Math.max(0, to - from + 1);
    }

    first = last + 1;
  }

  return count;
}

console.log(periods());
