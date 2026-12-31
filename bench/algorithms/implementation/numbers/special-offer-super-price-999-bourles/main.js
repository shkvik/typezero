import { readBigPair } from "../../../shared/shared.js";

function specialPrice(price, lowered) {
  let best = price;

  for (let nines = 10n; nines <= 1000000000000000000n; nines *= 10n) {
    const candidate = ((price + 1n) / nines) * nines - 1n;

    if (candidate < price - lowered || candidate < 0n) {
      break;
    }

    best = candidate;

    if (nines === 1000000000000000000n) {
      break;
    }
  }

  return best;
}

const [price, lowered] = readBigPair();

console.log(String(specialPrice(price, lowered)));
