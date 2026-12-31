import { maxBig, minBig, readBigInt, readBigInts } from "../../../shared/shared.js";

const WHOLE = 840;
const limit = readBigInt();
/** The most whole blocks of one weight that are left for each sum of the others. */
let most = new Array(WHOLE * 8 + 1).fill(-1);

most[0] = 0;

for (const [index, count] of readBigInts().entries()) {
  const weight = index + 1;
  const whole = WHOLE / weight;
  const next = new Array(most.length).fill(-1);
  const left = [];

  for (let taken = 0; taken < whole && taken <= count; taken++) {
    left.push(Number((count - BigInt(taken)) / BigInt(whole)));
  }

  for (const [sum, blocks] of most.entries()) {
    if (blocks < 0) {
      continue;
    }

    for (const [taken, more] of left.entries()) {
      const place = sum + taken * weight;

      next[place] = Math.max(next[place], blocks + more);
    }
  }

  most = next;
}

let best = 0n;

for (const [place, blocks] of most.entries()) {
  const sum = BigInt(place);

  if (blocks >= 0 && sum <= limit) {
    const used = minBig(BigInt(blocks), (limit - sum) / BigInt(WHOLE));

    best = maxBig(best, sum + used * BigInt(WHOLE));
  }
}

console.log(String(best));
