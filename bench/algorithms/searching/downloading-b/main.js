import { readTriple } from "../../shared/shared.js";

const kFar = 1000000000000000000;
const [bytes, time, pace] = readTriple();
const readPack = () => {
  const [size, own, price] = readTriple();

  return { size, pace: own, price };
};
const one = readPack();
const other = readPack();

function cheapest(first, second) {
  let best = kFar;

  for (let count = 0; ; count++) {
    const loaded = Math.min(bytes, count * first.size);
    const left = bytes - loaded;
    const rest = time - loaded * first.pace;
    const paid = count * first.price;

    if (rest < 0) {
      break;
    }

    if (left * pace <= rest) {
      best = Math.min(best, paid);
    } else if (second.pace < pace && second.size > 0) {
      const gain = pace - second.pace;

      if (gain > 0) {
        const needed = Math.trunc((left * pace - rest + gain - 1) / gain);

        if (needed <= left) {
          const packs = Math.trunc((needed + second.size - 1) / second.size);

          best = Math.min(best, paid + packs * second.price);
        }
      }
    }

    if (left === 0) {
      break;
    }
  }

  return best;
}

const best = Math.min(cheapest(one, other), cheapest(other, one));

console.log(best === kFar ? -1 : best);
