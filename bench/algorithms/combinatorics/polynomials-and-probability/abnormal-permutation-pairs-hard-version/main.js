import { multiply, readPair } from "../../../shared/shared.js";

const [size, modulo] = readPair();

function pairs() {
  if (modulo <= 0) {
    return 0;
  }

  const middle = Math.trunc((size * (size - 1)) / 2) + size;
  const width = 2 * middle + 1;
  let counts = new Array(width).fill(0);
  let answer = 0;

  counts[middle] = 1 % modulo;

  for (let length = 2; length <= size; length++) {
    const reach = Math.trunc(((length - 1) * (length - 2)) / 2);
    let above = 0;
    let sum = 0;

    for (let gap = reach; gap >= 1; gap--) {
      if (gap < length) {
        sum = (sum + multiply(length - gap, above, modulo)) % modulo;
      }

      above = (above + counts[middle + gap]) % modulo;
    }

    answer = (multiply(answer, length, modulo) + sum) % modulo;

    const next = new Array(width).fill(0);
    const most = Math.trunc((length * (length - 1)) / 2);
    let window = 0;
    const first = new Array(width).fill(0);

    for (let place = middle - reach; place <= middle + most; place++) {
      window += counts[place];

      if (place - length >= 0) {
        window -= counts[place - length];
      }

      window %= modulo;
      first[place] = window;
    }

    window = 0;

    for (let place = middle + most; place >= middle - most; place--) {
      window += first[place];

      if (place + length < width) {
        window -= first[place + length];
      }

      window %= modulo;
      next[place] = window < 0 ? window + modulo : window;
    }

    counts = next;
  }

  return ((answer % modulo) + modulo) % modulo;
}

console.log(pairs());
