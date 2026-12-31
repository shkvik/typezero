import { readPair } from "../../../shared/shared.js";

const kFar = 1000000000000000;

function luckyDigit(digit) {
  return digit === 4 || digit === 7 ? 1 : 0;
}

function lucky(value) {
  let count = 0;

  for (let rest = value; rest > 0; rest = Math.trunc(rest / 10)) {
    count += luckyDigit(rest % 10);
  }

  return count;
}

const known = new Map();

function single(least, count) {
  if (count < 0) {
    return kFar;
  }

  if (least <= 9) {
    if (count >= 2) {
      let value = 0;

      for (let index = 0; index < count; index++) {
        value = value * 10 + 4;
      }

      return value;
    }

    let value = least;

    while (lucky(value) !== count) {
      value++;
    }

    return value;
  }

  const code = least * 64 + count;
  const ready = known.get(code);

  if (ready !== undefined) {
    return ready;
  }

  let best = kFar;

  for (let digit = 0; digit <= 9; digit++) {
    const start =
      digit >= least % 10 ? Math.trunc(least / 10) : Math.trunc(least / 10) + 1;
    const head = single(start, count - luckyDigit(digit));

    if (head < kFar) {
      best = Math.min(best, head * 10 + digit);
    }
  }

  known.set(code, best);

  return best;
}

function smallest(counts, least, depth) {
  if (counts.length === 1) {
    return single(least, counts[0]);
  }

  if (depth > 13) {
    return kFar;
  }

  let best = kFar;

  for (let digit = 0; digit <= 9; digit++) {
    const heads = [];
    let isFine = true;

    for (const [index, count] of counts.entries()) {
      const place = digit + index;
      const head = count - luckyDigit(place % 10);

      if (Math.trunc(place / 10) === heads.length) {
        heads.push(head);
      } else if (heads[Math.trunc(place / 10)] !== head) {
        isFine = false;
        break;
      }

      if (head < 0) {
        isFine = false;
        break;
      }
    }

    if (!isFine) {
      continue;
    }

    const start =
      digit >= least % 10 ? Math.trunc(least / 10) : Math.trunc(least / 10) + 1;
    const head = smallest(heads, start, depth + 1);

    if (head < kFar) {
      best = Math.min(best, head * 10 + digit);
    }
  }

  return best;
}

function interval(start, length) {
  if (length >= 1000) {
    const head = Math.trunc(start / 10);
    const last = Math.trunc((start + length - 1) / 10);

    return interval(head, last - head + 1) * 10 + (start % 10);
  }

  const counts = [];

  for (let index = 0; index < length; index++) {
    counts.push(lucky(start + index));
  }

  return smallest(counts, start + 1, 0);
}

const [start, length] = readPair();

console.log(interval(start, length));
