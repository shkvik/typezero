import { maxBig, minBig, readBigInts } from "../../../shared/shared.js";

const [l1 = 0n, r1 = 0n, l2 = 0n, r2 = 0n, k = 0n] = readBigInts();
const from = maxBig(l1, l2);
const to = minBig(r1, r2);
const isBusy = from <= k && k <= to;

console.log(String(maxBig(0n, to - from + 1n - (isBusy ? 1n : 0n))));
