import { readTriple } from "../../../shared/shared.js";

const [mostA, mostB, mostN] = readTriple();
function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function divisorsOf(value) {
  const divisors = [];

  for (let divisor = 1; divisor * divisor <= value; divisor++) {
    if (value % divisor === 0) {
      divisors.push(divisor);

      if (divisor * divisor !== value) {
        divisors.push(Math.trunc(value / divisor));
      }
    }
  }

  return divisors;
}

function count(nines, divisor, part, scale, first) {
  const extra = first * part - divisor * scale;
  let found = 0;

  if (divisor <= 0 || common(divisor * scale, nines) !== divisor) {
    return 0;
  }

  for (let times = 1; scale * times * first < mostA; times++) {
    const shared = scale * times;

    if (extra * shared >= part) {
      break;
    }

    if (10 * extra * shared < part) {
      continue;
    }

    const own = Math.trunc((times * nines) / divisor);
    const n = first * extra * own;

    if (n >= mostN || n > nines || 10 * n <= nines) {
      continue;
    }

    for (let whole = 10; whole <= 100000; whole *= 10) {
      if (part <= 0 || whole % part !== 0) {
        continue;
      }

      const free = Math.trunc(whole / part);
      const second = extra * free;

      if (
        second * shared < mostB &&
        common(free, own) === 1 &&
        common(first, second) === 1
      ) {
        found++;
      }
    }
  }

  return found;
}

function main() {
  let triples = 0;

  const parts = divisorsOf(100000);

  for (let nines = 9; nines < 1000000000; nines = nines * 10 + 9) {
    for (const divisor of divisorsOf(nines)) {
      for (const part of parts) {
        if (part <= 0) {
          continue;
        }

        for (let scale = 1; scale < mostA; scale++) {
          const first = Math.trunc((divisor * scale) / part) + 1;

          if (first * scale >= mostA) {
            break;
          }

          const extra = first * part - divisor * scale;

          if (extra * scale < part) {
            triples += count(nines, divisor, part, scale, first);
          }
        }
      }
    }
  }

  console.log(triples);
}

main();
