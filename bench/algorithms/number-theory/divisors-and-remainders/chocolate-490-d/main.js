import { readBigPair } from "../../../shared/shared.js";

function times(bar, factor) {
  let total = 0n;

  for (const side of [bar.width, bar.height]) {
    for (
      let left = side;
      left > 0n && factor > 1n && left % factor === 0n;
      left /= factor
    ) {
      total++;
    }
  }

  return total;
}

function rest(bar) {
  let area = bar.width * bar.height;

  while (area > 0n && area % 2n === 0n) {
    area /= 2n;
  }

  while (area > 0n && area % 3n === 0n) {
    area /= 3n;
  }

  return area;
}

function reduce(bar, factor) {
  if (factor <= 1n) {
    return;
  }

  if (bar.width % factor === 0n) {
    bar.width = (bar.width / factor) * (factor - 1n);
  } else {
    bar.height = (bar.height / factor) * (factor - 1n);
  }
}

const [width, height] = readBigPair();
const [otherWidth, otherHeight] = readBigPair();
const first = { width, height };
const second = { width: otherWidth, height: otherHeight };

function level(one, other) {
  let minutes = 0n;

  for (const factor of [3n, 2n]) {
    while (times(one, factor) > times(other, factor)) {
      reduce(one, factor);
      minutes++;
    }

    while (times(other, factor) > times(one, factor)) {
      reduce(other, factor);
      minutes++;
    }
  }

  return minutes;
}

if (rest(first) === rest(second)) {
  console.log(String(level(first, second)));
  console.log(String(first.width), String(first.height));
  console.log(String(second.width), String(second.height));
} else {
  console.log(String(-1n));
}
