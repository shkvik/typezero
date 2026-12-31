import { readInts } from "../../shared/shared.js";

class Mix {
  constructor(cold, hot, extra) {
    this.cold = cold;
    this.hot = hot;
    this.extra = extra;
  }

  total() {
    return this.cold + this.hot;
  }

  isBetter(other) {
    const difference = this.extra * other.total() - other.extra * this.total();

    return difference < 0 || (difference === 0 && this.total() > other.total());
  }
}

function best(t1, t2, x1, x2, t0) {
  const below = t0 - t1;
  const above = t2 - t0;

  if (above === 0 && below === 0) {
    return new Mix(x1, x2, 0);
  }
  if (below === 0) {
    return new Mix(x1, 0, 0);
  }

  let found = new Mix(0, x2, above * x2);

  for (let cold = 1; cold <= x1 && above > 0; cold++) {
    const hot = Math.trunc((cold * below + above - 1) / above);
    if (hot > x2) {
      break;
    }

    const mix = new Mix(cold, hot, above * hot - below * cold);

    if (mix.isBetter(found)) {
      found = mix;
    }
  }

  return found;
}

const [t1 = 0, t2 = 0, x1 = 0, x2 = 0, t0 = 0] = readInts();
const mix = best(t1, t2, x1, x2, t0);

console.log(`${mix.cold} ${mix.hot}`);
