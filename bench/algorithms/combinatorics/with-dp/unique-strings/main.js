import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [length, block, added] = readTriple();
const factorials = new Factorials(2 * length + 1, kModulo);

function shortRuns(ones, zeros) {
  let ways = 0;

  for (let over = 0; over <= zeros && over * block <= ones; over++) {
    const left = ones - over * block + zeros - 1;
    const chosen = factorials.choose(zeros, over);
    const part = multiply(chosen, factorials.choose(left, zeros - 1), kModulo);

    ways += over % 2 === 0 ? part : kModulo - part;
  }

  return ways % kModulo;
}

function withRun(period, times) {
  let total = 0;

  for (let ones = 0; ones <= period && ones * times <= block + added; ones++) {
    if (ones === period) {
      total++;
      continue;
    }

    const zeros = period - ones;
    const share = power(zeros, kModulo - 2, kModulo);
    const marked = multiply(period, share, kModulo);
    const none = multiply(marked, shortRuns(ones, zeros), kModulo);

    total += factorials.choose(period, ones) - none + kModulo;
  }

  return total % kModulo;
}

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function main() {
  let total = 0;

  for (let period = 1; period <= length; period++) {
    if (length % period !== 0) {
      continue;
    }

    const times = Math.trunc(length / period);
    let turns = 0;

    for (let turn = 1; turn <= times; turn++) {
      if (common(turn, times) === 1) {
        turns++;
      }
    }

    total =
      (total + multiply(withRun(period, times), turns, kModulo)) % kModulo;
  }

  console.log(multiply(total, power(length, kModulo - 2, kModulo), kModulo));
}

main();
