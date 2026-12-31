import { readInt } from "../../shared/shared.js";

const most = readInt();

function root() {
  let value = Math.trunc(Math.trunc(Math.sqrt(most)));

  while (value * value > most) {
    value--;
  }

  return value;
}

const middle = root();
const small = [];
const large = [0];

for (let value = 0; value <= middle; value++) {
  small.push(Math.max(0, value - 1));

  if (value > 0) {
    large.push(Math.trunc(most / value) - 1);
  }
}

const primes = [];

for (let prime = 2; prime <= middle; prime++) {
  const before = small[prime - 1];

  if (small[prime] === before) {
    continue;
  }

  const square = prime * prime;

  if (square > most) {
    primes.push(prime);
    continue;
  }

  primes.push(prime);

  const rest = Math.trunc(most / prime);

  for (
    let part = 1;
    part <= Math.min(middle, Math.trunc(most / square));
    part++
  ) {
    const own = part * prime;
    const lower = own <= middle ? large[own] : small[Math.trunc(rest / part)];

    large[part] = large[part] - lower + before;
  }

  for (let value = middle; value >= square; value--) {
    small[value] = small[value] - small[Math.trunc(value / prime)] + before;
  }
}

function main() {
  let total = 0;

  for (const [index, prime] of primes.entries()) {
    if (prime * prime * prime <= most) {
      total++;
    }

    total += large[prime] - index - 1;
  }

  console.log(total);
}

main();
