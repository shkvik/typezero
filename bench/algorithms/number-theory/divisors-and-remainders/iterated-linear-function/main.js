import { readBigInts } from "../../../shared/shared.js";

const MODULO = 1000000007n;

class Linear {
  constructor(a, b) {
    this.a = a;
    this.b = b;
  }

  valueAt(x) {
    return (this.a * x + this.b) % MODULO;
  }

  after(first) {
    return new Linear((this.a * first.a) % MODULO, this.valueAt(first.b));
  }

  repeated(times) {
    if (times === 0n) {
      return new Linear(1n, 0n);
    }
    const half = this.repeated(times / 2n);
    const whole = half.after(half);
    return times % 2n === 0n ? whole : whole.after(this);
  }
}

const [a, b, times, x] = readBigInts();
console.log(String(new Linear(a, b).repeated(times).valueAt(x)));
