import { maxBig, readBigTriple } from "../../shared/shared.js";

const [breakfasts, dinners, suppers] = readBigTriple();
const most = maxBig(breakfasts, dinners, suppers);
const missed = (count) => maxBig(0n, most - 1n - count);

console.log(String(missed(breakfasts) + missed(dinners) + missed(suppers)));
