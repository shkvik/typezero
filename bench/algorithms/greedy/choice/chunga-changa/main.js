import { maxBig, readBigTriple } from "../../../shared/shared.js";

const [sasha, masha, price] = readBigTriple();

if (price > 0n) {
  const first = sasha % price;
  const second = masha % price;
  const isMore = first + second >= price;
  const gift = isMore ? price - maxBig(first, second) : 0n;

  console.log(`${(sasha + masha) / price} ${gift}`);
}
