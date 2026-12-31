import { readPair } from "../../shared/shared.js";

const [holes, closed] = readPair();
const whole = holes + 1;
const wide = holes - closed;

function root(value) {
  let result = Math.trunc(Math.floor(Math.sqrt(value)));

  while (result * result > value) {
    result--;
  }

  while ((result + 1) * (result + 1) <= value) {
    result++;
  }

  return result;
}

function pairs(place) {
  const rest = whole - place;
  const most = 3 * place * rest - 1;
  const middle = root(most);
  const firstLow = place + closed + 1;
  const firstHigh = Math.min(place + wide, middle);
  const secondLow = rest + closed + 1;
  const secondHigh = rest + wide;
  const full = Math.min(firstHigh, Math.trunc(most / Math.max(1, secondHigh)));
  let count = Math.max(0, full - firstLow + 1) * (secondHigh - secondLow + 1);

  for (let first = Math.max(firstLow, full + 1); first <= firstHigh; first++) {
    const last = Math.trunc(most / Math.max(1, first));

    if (last < secondLow) {
      break;
    }

    count += last - secondLow + 1;
  }

  const start = Math.max(firstLow, middle + 1);

  for (
    let second = secondLow;
    second <= Math.min(middle, secondHigh);
    second++
  ) {
    const last = Math.min(place + wide, Math.trunc(most / Math.max(1, second)));

    if (last < start) {
      break;
    }

    count += last - start + 1;
  }

  return count;
}

function main() {
  let total = 0;

  for (let place = closed + 1; 2 * place <= whole; place++) {
    if (place <= wide) {
      total += pairs(place) * (2 * place === whole ? 1 : 2);
    }
  }

  console.log(3 * total);
}

main();
