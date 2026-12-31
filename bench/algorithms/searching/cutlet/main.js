import { minBig, readBigPair } from "../../shared/shared.js";

const kNever = 1000000000n;

class SmallestInWindow {
  constructor(width) {
    this.width = width;

    this.head = 0n;
    this.places = [];
    this.values = [];
  }

  push(place, value) {
    while (
      BigInt(this.places.length) > this.head &&
      (this.values[BigInt(this.values.length) - 1n] ?? 0) >= value
    ) {
      this.places.pop();
      this.values.pop();
    }

    this.places.push(place);
    this.values.push(value);

    while ((this.places[this.head] ?? 0) < place - this.width) {
      this.head++;
    }
  }

  smallest() {
    return this.values[this.head] ?? kNever;
  }
}

function flipsFor(size, periods) {
  let best = new Array(Number(size + 1n)).fill(kNever);

  if (0n >= 0 && 0n < best.length) {
    best[0n] = 0n;
  }

  for (let period = 0n; period < periods; period++) {
    const [from, to] = readBigPair();
    const next = best.slice();
    const twice = new SmallestInWindow(to - from);
    const once = new SmallestInWindow(to - from);

    for (let place = 0n; place <= minBig(size, to); place++) {
      twice.push(place, best[place] ?? 0);
      if (place >= 0 && place < next.length) {
        next[place] = minBig(next[place] ?? 0, twice.smallest() + 2n);
      }
    }

    for (let place = to; place >= 0n; place--) {
      const other = to - place;

      once.push(other, other <= size ? (best[other] ?? 0) : kNever);

      if (place <= size) {
        if (place >= 0 && place < next.length) {
          next[place] = minBig(next[place] ?? 0, once.smallest() + 1n);
        }
      }
    }

    best = next;
  }

  return best[size] ?? 0;
}

const [size, periods] = readBigPair();
const flips = flipsFor(size, periods);

if (flips >= kNever) {
  console.log("Hungry");
} else {
  console.log(`Full\n${flips}`);
}
