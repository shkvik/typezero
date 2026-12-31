import { minBig, readBigPair } from "../../../shared/shared.js";

function split(sum, length) {
  const counts = new Map();
  let extra = length;
  let top = 0n;

  for (let bit = 0n; bit < 62n; bit++) {
    if (((sum >> bit) & 1n) === 1n) {
      counts.set(bit, 1n);
      extra--;
      top = bit;
    }
  }

  if (extra < 0n) {
    return undefined;
  }

  while (true) {
    const count = counts.get(top) ?? 0n;

    if (count > extra) {
      break;
    }

    extra -= count;
    counts.set(top, 0n);
    counts.set(top - 1n, (counts.get(top - 1n) ?? 0n) + 2n * count);
    top--;
  }

  const powers = [];

  for (let bit = top; bit >= minBig(top, 0n) - 1n; bit--) {
    for (let index = 0n; index < (counts.get(bit) ?? 0n); index++) {
      powers.push(bit);
    }
  }

  let last = powers.pop() ?? 0n;

  for (; extra > 0n; extra--) {
    last--;
    powers.push(last);
  }

  powers.push(last);

  return powers;
}

const [sum, length] = readBigPair();
const powers = split(sum, length);

if (powers === undefined) {
  console.log("No");
} else {
  console.log("Yes");
  console.log(powers.join(" "));
}
